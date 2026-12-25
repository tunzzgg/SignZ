import SwiftUI
import UIKit
import Network
import CoreTelephony

/// Battery and network status for the SignZ floating indicator.
/// Note: iOS does not provide a public API for the exact status-bar
/// percentage or the actual Airplane Mode switch state. Battery percentage
/// and Airplane Mode detection therefore use the closest public-API values.
@MainActor
final class SignZStatusMonitor: ObservableObject {
    enum NetworkKind {
        case wifi
        case cellular
        case offline
    }

    @Published private(set) var batteryLevel: Double? = nil
    @Published private(set) var batteryState: UIDevice.BatteryState = .unknown
    @Published private(set) var isLowPowerMode = ProcessInfo.processInfo.isLowPowerModeEnabled
    @Published private(set) var networkKind: NetworkKind = .offline
    @Published private(set) var cellularLabel = "LTE"

    private let pathMonitor = NWPathMonitor()
    private let monitorQueue = DispatchQueue(label: "com.signz.status-monitor")
    private let telephonyInfo = CTTelephonyNetworkInfo()

    /// Best-effort only: iOS does not expose Airplane Mode directly.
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
            Task { @MainActor in self?.refreshBattery() }
        }

        center.addObserver(
            forName: UIDevice.batteryStateDidChangeNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor in self?.refreshBattery() }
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
            Task { @MainActor in self?.refreshRadioTechnology() }
        }
    }

    private func refreshBattery() {
        let level = UIDevice.current.batteryLevel

        // Do not add/subtract a guessed correction. UIKit's value is the
        // public battery reading; iOS may still round the status-bar value
        // differently because Apple does not expose that exact value.
        batteryLevel = level >= 0
            ? min(max(Double(level), 0), 1)
            : nil

        batteryState = UIDevice.current.batteryState
    }

    private func refreshPowerMode() {
        isLowPowerMode = ProcessInfo.processInfo.isLowPowerModeEnabled
    }

    private func refreshRadioTechnology() {
        let technologies = telephonyInfo.serviceCurrentRadioAccessTechnology ?? [:]
        guard let technology = technologies.values.first else { return }

        if technology == CTRadioAccessTechnologyLTE ||
            technology == CTRadioAccessTechnologyNRNSA ||
            technology == CTRadioAccessTechnologyNR {
            cellularLabel = "LTE"
        } else {
            cellularLabel = "3G"
        }
    }
}

struct SignZStatusIndicator: View {
    @StateObject private var status = SignZStatusMonitor()

    // Compact layout inspired by the reference image.
    private let viewWidth: CGFloat = 56
    private let viewHeight: CGFloat = 60
    private let centerX: CGFloat = 28
    private let ringCenterY: CGFloat = 30
    private let ringSize: CGFloat = 42
    private let ringWidth: CGFloat = 3.2

    private var batteryColor: Color {
        if status.batteryState == .charging || status.batteryState == .full {
            return Color(red: 0.20, green: 0.72, blue: 0.34)
        }

        if let level = status.batteryLevel, level <= 0.20 {
            return Color(red: 0.92, green: 0.22, blue: 0.34)
        }

        if status.isLowPowerMode {
            return Color(red: 0.96, green: 0.68, blue: 0.12)
        }

        return .primary
    }

    private var batteryText: String {
        guard let level = status.batteryLevel else { return "--" }
        return "\(Int((level * 100).rounded()))"
    }

    var body: some View {
        ZStack {
            // Pale grey background arc.
            Circle()
                .trim(from: 0.125, to: 0.875)
                .stroke(
                    Color.primary.opacity(0.15),
                    style: StrokeStyle(lineWidth: ringWidth, lineCap: .round)
                )
                .frame(width: ringSize, height: ringSize)
                .rotationEffect(.degrees(90))
                .position(x: centerX, y: ringCenterY)

            // Battery level arc, drawn over the grey track.
            if let level = status.batteryLevel {
                Circle()
                    .trim(from: 0.125, to: 0.125 + (0.75 * level))
                    .stroke(
                        batteryColor,
                        style: StrokeStyle(lineWidth: ringWidth, lineCap: .round)
                    )
                    .frame(width: ringSize, height: ringSize)
                    .rotationEffect(.degrees(90))
                    .position(x: centerX, y: ringCenterY)
            }

            // Percentage is plain text above the arc (no enclosing badge).
            Text(batteryText)
                .font(.system(size: 14, weight: .bold, design: .rounded))
                .monospacedDigit()
                .foregroundStyle(.primary)
                .frame(width: viewWidth, height: 17)
                .position(x: centerX, y: 5.5)
                .zIndex(2)

            // Network icon / label is centered inside the ring.
            networkSymbol
                .frame(width: 28, height: 23)
                .position(x: centerX, y: ringCenterY + 1)

            // Four small dots follow a lower circular arc, outside the ring.
            if status.isAirplaneModeLikely {
                Image(systemName: "airplane")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(.primary)
                    .frame(width: 20, height: 14)
                    .position(x: centerX, y: 53)
            } else {
                SignZDotArc(
                    center: CGPoint(x: centerX, y: ringCenterY),
                    radius: 24.5,
                    dotSize: 2.7,
                    angles: [58, 78, 102, 122]
                )
            }
        }
        .frame(width: viewWidth, height: viewHeight)
        .contentShape(Rectangle())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityDescription)
    }

    @ViewBuilder
    private var networkSymbol: some View {
        switch status.networkKind {
        case .wifi:
            Image(systemName: "wifi")
                .font(.system(size: 19, weight: .semibold))
                .foregroundStyle(.primary)

        case .cellular:
            Text(status.cellularLabel)
                .font(.system(size: 11, weight: .heavy, design: .rounded))
                .foregroundStyle(.primary)

        case .offline:
            if status.isAirplaneModeLikely {
                Image(systemName: "airplane")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(.primary)
            } else {
                Image(systemName: "xmark")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(.secondary)
            }
        }
    }

    private var accessibilityDescription: String {
        let network: String

        switch status.networkKind {
        case .wifi:
            network = "Wi-Fi"
        case .cellular:
            network = "Máº¡ng di Äá»ng"
        case .offline:
            network = status.isAirplaneModeLikely
                ? "Cháº¿ Äá» mÃ¡y bay"
                : "KhÃ´ng cÃ³ káº¿t ná»i máº¡ng"
        }

        return "Pin \(batteryText) pháº§n trÄm, \(network)"
    }
}

private struct SignZDotArc: View {
    let center: CGPoint
    let radius: CGFloat
    let dotSize: CGFloat
    let angles: [CGFloat]

    var body: some View {
        GeometryReader { _ in
            ForEach(angles.indices, id: \.self) { index in
                let radians = angles[index] * .pi / 180

                Circle()
                    .fill(Color.primary.opacity(0.92))
                    .frame(width: dotSize, height: dotSize)
                    .position(
                        x: center.x + radius * cos(radians),
                        y: center.y + radius * sin(radians)
                    )
            }
        }
        .allowsHitTesting(false)
    }
}
