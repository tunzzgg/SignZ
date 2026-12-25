
import SwiftUI
import UIKit
import Network
import CoreTelephony

// MARK: - Status Monitor

@MainActor
final class SignZStatusMonitor: ObservableObject {

    enum NetworkKind {
        case wifi
        case cellular
        case offline
    }

    @Published private(set) var batteryLevel: Double? = nil
    @Published private(set) var batteryState: UIDevice.BatteryState = .unknown
    @Published private(set) var isLowPowerMode =
        ProcessInfo.processInfo.isLowPowerModeEnabled
    @Published private(set) var networkKind: NetworkKind = .offline
    @Published private(set) var cellularLabel = "LTE"

    private let pathMonitor = NWPathMonitor()
    private let monitorQueue = DispatchQueue(
        label: "com.signz.status-monitor"
    )
    private let telephonyInfo = CTTelephonyNetworkInfo()

    var isAirplaneModeLikely: Bool {
        networkKind == .offline &&
        (telephonyInfo.serviceCurrentRadioAccessTechnology?.isEmpty ?? true)
    }

    init() {
        UIDevice.current.isBatteryMonitoringEnabled = true

        refreshBattery()
        refreshPowerMode()
        refreshRadioTechnology()
        observeSystemChanges()

        pathMonitor.pathUpdateHandler = { [weak self] path in

            let kind: NetworkKind

            if path.status != .satisfied {
                kind = .offline
            } else if path.usesInterfaceType(.wifi) {
                kind = .wifi
            } else if path.usesInterfaceType(.cellular) {
                kind = .cellular
            } else {
                kind = .offline
            }

            Task { @MainActor [weak self] in
                self?.networkKind = kind
                self?.refreshRadioTechnology()
            }
        }

        pathMonitor.start(queue: monitorQueue)
    }

    deinit {
        pathMonitor.cancel()
    }

    private func observeSystemChanges() {
        let center = NotificationCenter.default

        center.addObserver(
            forName: UIDevice.batteryLevelDidChangeNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor in
                self?.refreshBattery()
            }
        }

        center.addObserver(
            forName: UIDevice.batteryStateDidChangeNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor in
                self?.refreshBattery()
            }
        }

        center.addObserver(
            forName: UIApplication.didBecomeActiveNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor in
                self?.refreshBattery()
                self?.refreshPowerMode()
                self?.refreshRadioTechnology()
            }
        }

        center.addObserver(
            forName: NSNotification.Name.CTServiceRadioAccessTechnologyDidChange,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor in
                self?.refreshRadioTechnology()
            }
        }
    }

    private func refreshBattery() {
        let level = UIDevice.current.batteryLevel

        batteryLevel = level >= 0
            ? min(max(Double(level), 0), 1)
            : nil

        batteryState = UIDevice.current.batteryState
    }

    private func refreshPowerMode() {
        isLowPowerMode =
            ProcessInfo.processInfo.isLowPowerModeEnabled
    }

    private func refreshRadioTechnology() {
        let technologies =
            telephonyInfo.serviceCurrentRadioAccessTechnology ?? [:]

        guard let technology = technologies.values.first else {
            return
        }

        if technology == CTRadioAccessTechnologyLTE ||
            technology == CTRadioAccessTechnologyNRNSA ||
            technology == CTRadioAccessTechnologyNR {

            cellularLabel = "LTE"

        } else {
            cellularLabel = "3G"
        }
    }
}

// MARK: - Status Indicator

struct SignZStatusIndicator: View {

    @StateObject private var status = SignZStatusMonitor()

    private let ringSize: CGFloat = 44
    private let ringWidth: CGFloat = 3.2

    // MARK: Battery Color

    private var batteryColor: Color {

        if status.batteryState == .charging ||
            status.batteryState == .full {

            return Color(
                red: 0.20,
                green: 0.72,
                blue: 0.34
            )
        }

        if status.isLowPowerMode {
            return Color(
                red: 0.96,
                green: 0.68,
                blue: 0.12
            )
        }

        return .primary
    }

    // MARK: Battery Percentage

    private var batteryText: String {
        guard let level = status.batteryLevel else {
            return "--"
        }

        return "\(Int((level * 100).rounded()))"
    }

    // MARK: Body

    var body: some View {

        ZStack {

            // Main circular battery indicator

            ZStack {

                // Grey background arc

                Circle()
                    .trim(from: 0.125, to: 0.875)
                    .stroke(
                        Color.primary.opacity(0.15),
                        style: StrokeStyle(
                            lineWidth: ringWidth,
                            lineCap: .round
                        )
                    )
                    .rotationEffect(.degrees(90))

                // Battery percentage arc

                if let level = status.batteryLevel {

                    Circle()
                        .trim(
                            from: 0.125,
                            to: 0.125 + (0.75 * level)
                        )
                        .stroke(
                            batteryColor,
                            style: StrokeStyle(
                                lineWidth: ringWidth,
                                lineCap: .round
                            )
                        )
                        .rotationEffect(.degrees(90))
                }

                // Wi-Fi / LTE / X
                // Precisely centered inside the circle.

                networkSymbol
                    .frame(
                        width: ringSize,
                        height: ringSize,
                        alignment: .center
                    )

                // Battery percentage
                // No circular background.
                // No circular border.
                // No rotating percentage ring.

                Text(batteryText)
                    .font(
                        .system(
                            size: 10.5,
                            weight: .bold,
                            design: .rounded
                        )
                    )
                    .monospacedDigit()
                    .foregroundStyle(batteryColor)
                    .fixedSize()
                    .position(
                        x: ringSize / 2,
                        y: 1
                    )
                    .zIndex(2)
            }
            .frame(
                width: ringSize,
                height: ringSize
            )

            // Signal dots
            // Airplane icon replaces the dots when applicable.

            if !status.isAirplaneModeLikely {

                SignZDotArc(
                    ringSize: ringSize,
                    radius: 16.5,
                    dotSize: 2.2
                )
            }
        }
        .frame(
            width: ringSize,
            height: ringSize
        )
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityDescription)
    }

    // MARK: Network Symbol

    @ViewBuilder
    private var networkSymbol: some View {

        switch status.networkKind {

        case .wifi:

            Image(systemName: "wifi")
                .font(
                    .system(
                        size: 17,
                        weight: .semibold
                    )
                )
                .foregroundStyle(.primary)

        case .cellular:

            Text(status.cellularLabel)
                .font(
                    .system(
                        size: 10.5,
                        weight: .heavy,
                        design: .rounded
                    )
                )
                .foregroundStyle(.primary)

        case .offline:

            if status.isAirplaneModeLikely {

                Image(systemName: "airplane")
                    .font(
                        .system(
                            size: 16,
                            weight: .semibold
                        )
                    )
                    .foregroundStyle(.primary)

            } else {

                Image(systemName: "xmark")
                    .font(
                        .system(
                            size: 14,
                            weight: .bold
                        )
                    )
                    .foregroundStyle(.secondary)
            }
        }
    }

    // MARK: Accessibility

    private var accessibilityDescription: String {

        let network: String

        switch status.networkKind {

        case .wifi:
            network = "Wi-Fi"

        case .cellular:
            network = "Mạng di động"

        case .offline:
            network = status.isAirplaneModeLikely
                ? "Chế độ máy bay"
                : "Không có kết nối mạng"
        }

        return "Pin \(batteryText) phần trăm, \(network)"
    }
}

// MARK: - Compact Signal Dots

private struct SignZDotArc: View {

    let ringSize: CGFloat
    let radius: CGFloat
    let dotSize: CGFloat

    // Four dots follow one compact circular curve.
    // Reduced spacing keeps them away from the upper arc.

    private let angles: [CGFloat] = [
        64,
        82,
        98,
        116
    ]

    var body: some View {

        ZStack {

            ForEach(
                angles.indices,
                id: \.self
            ) { index in

                let radians =
                    angles[index] * .pi / 180

                Circle()
                    .fill(Color.primary.opacity(0.9))
                    .frame(
                        width: dotSize,
                        height: dotSize
                    )
                    .position(
                        x: ringSize / 2 +
                            radius * cos(radians),

                        y: ringSize / 2 +
                            radius * sin(radians)
                    )
            }
        }
        .frame(
            width: ringSize,
            height: ringSize
        )
        .allowsHitTesting(false)
    }
}
