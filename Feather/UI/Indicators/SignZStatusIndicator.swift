import SwiftUI
import UIKit
import Network
import CoreTelephony

@MainActor
final class SignZStatusMonitor: ObservableObject {
    enum NetworkKind { case wifi, cellular, offline }

    @Published private(set) var batteryLevel: Double?
    @Published private(set) var batteryState: UIDevice.BatteryState = .unknown
    @Published private(set) var isLowPowerMode = ProcessInfo.processInfo.isLowPowerModeEnabled
    @Published private(set) var networkKind: NetworkKind = .offline
    @Published private(set) var cellularLabel = "LTE"
    @Published private(set) var isAirplaneModeLikely = false
    @Published private(set) var isVPNActive = false

    private let pathMonitor = NWPathMonitor()
    private let monitorQueue = DispatchQueue(label: "com.signz.status-monitor")
    private let telephonyInfo = CTTelephonyNetworkInfo()
    private var observers: [NSObjectProtocol] = []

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
                self?.isVPNActive = path.availableInterfaces.contains { interface in
                    let name = interface.name.lowercased()
                    return name.hasPrefix("utun") || name.hasPrefix("ipsec") ||
                        name.hasPrefix("ppp") || name.hasPrefix("tun") ||
                        name.hasPrefix("tap") || name.hasPrefix("wg")
                }
                self?.refreshRadioTechnology()
            }
        }
        pathMonitor.start(queue: monitorQueue)
    }

    deinit {
        pathMonitor.cancel()
        observers.forEach(NotificationCenter.default.removeObserver)
    }

    private func observeSystemChanges() {
        let center = NotificationCenter.default

        observers.append(center.addObserver(
            forName: UIDevice.batteryLevelDidChangeNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor in self?.refreshBattery() }
        })

        observers.append(center.addObserver(
            forName: UIDevice.batteryStateDidChangeNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor in self?.refreshBattery() }
        })

        observers.append(center.addObserver(
            forName: UIApplication.didBecomeActiveNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor in
                self?.refreshBattery()
                self?.refreshPowerMode()
                self?.refreshRadioTechnology()
            }
        })

        observers.append(center.addObserver(
            forName: NSNotification.Name.CTServiceRadioAccessTechnologyDidChange,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor in self?.refreshRadioTechnology() }
        })
    }

    private func refreshBattery() {
        let level = UIDevice.current.batteryLevel
        batteryLevel = level >= 0 ? min(max(Double(level), 0), 1) : nil
        batteryState = UIDevice.current.batteryState
    }

    private func refreshPowerMode() {
        isLowPowerMode = ProcessInfo.processInfo.isLowPowerModeEnabled
    }

    private func refreshRadioTechnology() {
        let technologies = telephonyInfo.serviceCurrentRadioAccessTechnology ?? [:]
        let technology = technologies.values.first

        // iOS does not expose the exact Airplane Mode switch state publicly.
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
        if let level = status.batteryLevel, level <= 0.20 {
            return Color(red: 0.92, green: 0.25, blue: 0.32)
        }
        return .primary
    }

    private var batteryProgress: CGFloat {
        CGFloat(status.batteryLevel ?? 0)
    }

    var body: some View {
        VStack(spacing: 0) {
            ZStack {
                Circle()
                    .trim(from: 0.125, to: 0.875)
                    .stroke(
                        Color.primary.opacity(0.15),
                        style: StrokeStyle(lineWidth: 2.8, lineCap: .round)
                    )
                    .rotationEffect(.degrees(90))

                Circle()
                    .trim(from: 0.125, to: 0.125 + 0.75 * batteryProgress)
                    .stroke(
                        batteryColor,
                        style: StrokeStyle(lineWidth: 2.8, lineCap: .round)
                    )
                    .rotationEffect(.degrees(90))

                networkSymbol
                    .frame(width: 30, height: 22)
                    .position(x: 24, y: 24)
            }
            .frame(width: 48, height: 48)

            if status.isAirplaneModeLikely {
                Image(systemName: "airplane")
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundStyle(.primary)
                    .frame(width: 36, height: 9)
                    .padding(.top, -1)
            } else {
                SignZDotArc()
                    .frame(width: 36, height: 9)
                    .padding(.top, -1)
            }

            if status.isVPNActive {
                Image(systemName: "lock.shield.fill")
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundStyle(Color.green)
                    .padding(.top, 3)
                    .accessibilityLabel("VPN đang kết nối")
            }
        }
        .frame(width: 48, alignment: .top)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityDescription)
    }

    @ViewBuilder
    private var networkSymbol: some View {
        switch status.networkKind {
        case .wifi:
            Image(systemName: "wifi")
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(.primary)
        case .cellular:
            Text(status.cellularLabel)
                .font(.system(size: 10, weight: .heavy, design: .rounded))
                .foregroundStyle(.primary)
        case .offline:
            Image(systemName: "xmark")
                .font(.system(size: 13, weight: .bold))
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
        let vpn = status.isVPNActive ? ", VPN đang kết nối" : ""
        return "Pin, \(network)\(mode)\(vpn)"
    }
}

/// Four compact dots follow the lower curve of the battery ring without touching it.
private struct SignZDotArc: View {
    private let dotSize: CGFloat = 2.7
    private let points: [(x: CGFloat, y: CGFloat)] = [
        (5.0, 2.0), (13.0, 7.0), (23.0, 7.0), (31.0, 2.0)
    ]

    var body: some View {
        GeometryReader { proxy in
            ForEach(points.indices, id: \.self) { index in
                Circle()
                    .fill(Color.primary.opacity(0.92))
                    .frame(width: dotSize, height: dotSize)
                    .position(x: points[index].x, y: points[index].y)
            }
        }
    }
}
