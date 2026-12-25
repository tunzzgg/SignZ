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
                // Faint track beneath the 270-degree battery arc.
                Circle()
                    .trim(from: 0.125, to: 0.875)
                    .stroke(
                        Color.primary.opacity(0.15),
                        style: StrokeStyle(lineWidth: 3.2, lineCap: .round)
                    )
                    .rotationEffect(.degrees(90))

                // Live battery arc. No percentage number or badge is shown.
                Circle()
                    .trim(from: 0.125, to: 0.125 + 0.75 * batteryProgress)
                    .stroke(
                        batteryColor,
                        style: StrokeStyle(lineWidth: 3.2, lineCap: .round)
                    )
                    .rotationEffect(.degrees(90))

                // Wi-Fi / LTE / X sits at the exact center of the ring.
                networkSymbol
                    .frame(width: 32, height: 24)
                    .position(x: 28, y: 28)
            }
            .frame(width: 56, height: 56)

            if status.isAirplaneModeLikely {
                Image(systemName: "airplane")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(.primary)
                    .frame(width: 44, height: 12)
                    .offset(y: -1)
            } else {
                SignZDotArc()
                    .frame(width: 44, height: 12)
                    .offset(y: -1)
            }
        }
        .frame(width: 60, height: 69, alignment: .top)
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
            Image(systemName: "xmark")
                .font(.system(size: 15, weight: .bold))
                .foregroundStyle(.secondary)
        }
    }

    private var accessibilityDescription: String {
        let network: String
        switch status.networkKind {
        case .wifi: network = "Wi-Fi"
        case .cellular: network = "Máº¡ng di Äá»ng"
        case .offline: network = "KhÃ´ng cÃ³ káº¿t ná»i máº¡ng"
        }
        let mode = status.isAirplaneModeLikely ? ", cÃ³ thá» Äang báº­t cháº¿ Äá» mÃ¡y bay" : ""
        return "Pin, \(network)\(mode)"
    }
}

/// Four evenly spaced dots form a shallow U-shaped arc beneath the main ring.
private struct SignZDotArc: View {
    private let dotSize: CGFloat = 3.0
    private let points: [(x: CGFloat, y: CGFloat)] = [
        (7.0, 3.0), (16.0, 9.0), (28.0, 9.0), (37.0, 3.0)
    ]

    var body: some View {
        GeometryReader { proxy in
            ForEach(points.indices, id: \.self) { index in
                Circle()
                    .fill(Color.primary.opacity(0.92))
                    .frame(width: dotSize, height: dotSize)
                    .position(
                        x: points[index].x * proxy.size.width / 44,
                        y: points[index].y * proxy.size.height / 12
                    )
            }
        }
    }
}
