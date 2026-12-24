import SwiftUI
import UIKit
import Network
import CoreTelephony

/// Reads battery, charging, Low Power Mode and the active network using public APIs.
@MainActor
final class SignZStatusMonitor: ObservableObject {
    enum NetworkKind { case wifi, cellular, offline }

    @Published private(set) var batteryLevel: Double? = nil
    @Published private(set) var batteryState: UIDevice.BatteryState = .unknown
    @Published private(set) var isLowPowerMode = ProcessInfo.processInfo.isLowPowerModeEnabled
    @Published private(set) var networkKind: NetworkKind = .offline
    @Published private(set) var cellularLabel = "LTE"
    @Published private(set) var isAirplaneModeLikely = false

    private let pathMonitor = NWPathMonitor()
    private let monitorQueue = DispatchQueue(label: "com.signz.status-monitor")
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
                // Refresh the radio hint when the active route changes too.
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
        // UIKit reports a normalized battery value; no fixed +/- correction is applied.
        batteryLevel = level >= 0 ? min(max(Double(level), 0), 1) : nil
        batteryState = UIDevice.current.batteryState
    }

    private func refreshPowerMode() {
        isLowPowerMode = ProcessInfo.processInfo.isLowPowerModeEnabled
    }

    private func refreshRadioTechnology() {
        let technologies = telephonyInfo.serviceCurrentRadioAccessTechnology ?? [:]
        let technology = technologies.values.first

        // Best-effort only: iOS does not expose a public Airplane Mode status API.
        // A missing cellular radio technology can also mean no SIM/no coverage.
        isAirplaneModeLikely = technologies.isEmpty

        guard let technology else { return }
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

    private var batteryColor: Color {
        if status.batteryState == .charging || status.batteryState == .full {
            return Color(red: 0.20, green: 0.72, blue: 0.34)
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
        VStack(spacing: -5) {
            ZStack {
                // Pale full circular track underneath the live battery arc.
                Circle()
                    .trim(from: 0.125, to: 0.875)
                    .stroke(
                        Color.primary.opacity(0.14),
                        style: StrokeStyle(lineWidth: 3.5, lineCap: .round)
                    )
                    .rotationEffect(.degrees(90))

                if let level = status.batteryLevel {
                    Circle()
                        .trim(from: 0.125, to: 0.125 + 0.75 * level)
                        .stroke(
                            batteryColor,
                            style: StrokeStyle(lineWidth: 3.5, lineCap: .round)
                        )
                        .rotationEffect(.degrees(90))
                }

                // Keep Wi-Fi / LTE / 3G centered in the main ring, slightly higher.
                networkSymbol
                    .frame(width: 30, height: 23)
                    .offset(y: 8)

                // Small circular percentage badge overlaps and masks the top arc.
                Text(batteryText)
                    .font(.system(size: 11, weight: .bold, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(.primary)
                    .frame(width: 24, height: 24)
                    .background(Circle().fill(Color(uiColor: .systemBackground)))
                    .overlay(Circle().stroke(batteryColor, lineWidth: 2))
                    .shadow(color: Color(uiColor: .systemBackground).opacity(0.9), radius: 1)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                    .offset(y: -1)
            }
            .frame(width: 48, height: 48)

            // In likely Airplane Mode, replace the four SIM dots with an airplane.
            if status.isAirplaneModeLikely {
                Image(systemName: "airplane")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(.primary)
                    .frame(width: 43, height: 14)
                    .offset(y: -1)
            } else {
                SignZDotArc(size: 3.1)
                    .frame(width: 43, height: 13)
                    .offset(y: -1)
            }
        }
        .frame(width: 56, height: 56, alignment: .top)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityDescription)
    }

    @ViewBuilder
    private var networkSymbol: some View {
        switch status.networkKind {
        case .wifi:
            Image(systemName: "wifi")
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(.primary)
        case .cellular:
            Text(status.cellularLabel)
                .font(.system(size: 11, weight: .heavy, design: .rounded))
                .foregroundStyle(.primary)
        case .offline:
            Image(systemName: "xmark")
                .font(.system(size: 15, weight: .bold))
                .foregroundStyle(.secondary)
        }
    }

    private var accessibilityDescription: String {
        let network: String
        switch status.networkKind {
        case .wifi: network = "Wi-Fi"
        case .cellular: network = "Mạng di động"
        case .offline: network = "Không có kết nối mạng"
        }
        let mode = status.isAirplaneModeLikely ? ", có thể đang bật chế độ máy bay" : ""
        return "Pin \(batteryText) phần trăm, \(network)\(mode)"
    }
}

private struct SignZDotArc: View {
    let size: CGFloat

    private let positions: [(x: CGFloat, y: CGFloat)] = [
        (-11, 2), (-4, 7), (4, 7), (11, 2)
    ]

    var body: some View {
        GeometryReader { proxy in
            ForEach(positions.indices, id: \.self) { index in
                Circle()
                    .fill(Color.primary.opacity(0.92))
                    .frame(width: size, height: size)
                    .position(
                        x: proxy.size.width / 2 + positions[index].x,
                        y: positions[index].y + 1
                    )
            }
        }
    }
}
