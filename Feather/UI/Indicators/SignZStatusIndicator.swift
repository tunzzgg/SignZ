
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
    @Published private(set) var isAirplaneModeLikely = false

    private let pathMonitor = NWPathMonitor()
    private let monitorQueue = DispatchQueue(
        label: "com.signz.status-monitor"
    )

    private let telephonyInfo = CTTelephonyNetworkInfo()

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

    // MARK: Notifications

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

    // MARK: Battery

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

    // MARK: Network

    private func refreshRadioTechnology() {
        let technologies =
            telephonyInfo.serviceCurrentRadioAccessTechnology ?? [:]

        let technology = technologies.values.first

        // iOS không cung cấp API công khai để đọc trực tiếp
        // trạng thái chế độ máy bay.
        isAirplaneModeLikely = technologies.isEmpty

        guard let technology else {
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

            // Vòng tròn nền màu xám nhạt
            Circle()
                .trim(from: 0.125, to: 0.875)
                .stroke(
                    Color.primary.opacity(0.16),
                    style: StrokeStyle(
                        lineWidth: 3,
                        lineCap: .round
                    )
                )
                .rotationEffect(.degrees(90))

            // Vòng cung phần trăm pin
            if let level = status.batteryLevel {

                Circle()
                    .trim(
                        from: 0.125,
                        to: 0.125 + 0.75 * level
                    )
                    .stroke(
                        batteryColor,
                        style: StrokeStyle(
                            lineWidth: 3,
                            lineCap: .round
                        )
                    )
                    .rotationEffect(.degrees(90))
            }

            // Biểu tượng Wi-Fi / LTE ở trung tâm
            networkSymbol
                .frame(width: 27, height: 21)
                .offset(y: 8)

            // Huy hiệu phần trăm pin
            // Nền đặc giúp che đường cung phía sau
            Text(batteryText)
                .font(
                    .system(
                        size: 9.5,
                        weight: .bold,
                        design: .rounded
                    )
                )
                .monospacedDigit()
                .foregroundStyle(.primary)
                .frame(width: 20, height: 20)
                .background(
                    Circle()
                        .fill(Color(uiColor: .systemBackground))
                )
                .overlay(
                    Circle()
                        .stroke(
                            batteryColor,
                            lineWidth: 1.6
                        )
                )
                .position(x: 22, y: 1)
                .zIndex(2)

            // Chế độ máy bay hoặc bốn chấm sóng
            if status.isAirplaneModeLikely {

                Image(systemName: "airplane")
                    .font(
                        .system(
                            size: 11,
                            weight: .semibold
                        )
                    )
                    .foregroundStyle(.primary)
                    .position(x: 22, y: 43)

            } else {

                SignZDotArc(size: 2.8)
                    .frame(width: 44, height: 44)
            }
        }
        .frame(width: 44, height: 44)
        .frame(width: 50, height: 50)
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
                        size: 18,
                        weight: .semibold
                    )
                )
                .foregroundStyle(.primary)

        case .cellular:

            Text(status.cellularLabel)
                .font(
                    .system(
                        size: 11,
                        weight: .heavy,
                        design: .rounded
                    )
                )
                .foregroundStyle(.primary)

        case .offline:

            Image(systemName: "xmark")
                .font(
                    .system(
                        size: 15,
                        weight: .bold
                    )
                )
                .foregroundStyle(.secondary)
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
            network = "Không có kết nối mạng"
        }

        let mode = status.isAirplaneModeLikely
            ? ", có thể đang bật chế độ máy bay"
            : ""

        return "Pin \(batteryText) phần trăm, \(network)\(mode)"
    }
}

// MARK: - Four Circular Dots

private struct SignZDotArc: View {

    let size: CGFloat

    // Bốn vị trí nằm trên cung tròn phía dưới.
    // Tọa độ được tính theo cùng bán kính với vòng cung lớn.
    private let angles: [CGFloat] = [
        45,
        75,
        105,
        135
    ]

    var body: some View {

        GeometryReader { proxy in

            let centerX = proxy.size.width / 2
            let centerY = proxy.size.height / 2

            // Bán kính trùng với đường tâm của vòng cung.
            let radius = min(
                proxy.size.width,
                proxy.size.height
            ) / 2

            ForEach(angles.indices, id: \.self) { index in

                let radians = angles[index] * .pi / 180

                Circle()
                    .fill(Color.primary.opacity(0.92))
                    .frame(
                        width: size,
                        height: size
                    )
                    .position(
                        x: centerX + radius * cos(radians),
                        y: centerY + radius * sin(radians)
                    )
            }
        }
    }
}
