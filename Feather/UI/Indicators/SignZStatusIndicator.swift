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

        center.addObserver(forName: UIDevice.batteryLevelDidChangeNotification,
                           object: nil, queue: .main) { [weak self] _ in
            Task { @MainActor in self?.refreshBattery() }
        }

        center.addObserver(forName: UIDevice.batteryStateDidChangeNotification,
                           object: nil, queue: .main) { [weak self] _ in
            Task { @MainActor in self?.refreshBattery() }
        }

        center.addObserver(forName: UIApplication.didBecomeActiveNotification,
                           object: nil, queue: .main) { [weak self] _ in
            Task { @MainActor in
                self?.refreshBattery()
                self?.refreshPowerMode()
                self?.refreshRadioTechnology()
            }
        }

        center.addObserver(forName: NSNotification.Name.CTServiceRadioAccessTechnologyDidChange,
                           object: nil, queue: .main) { [weak self] _ in
            Task { @MainActor in self?.refreshRadioTechnology() }
        }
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

        // iOS khÃ´ng cÃ³ API cÃ´ng khai Äá» Äá»c trá»±c tiáº¿p cháº¿ Äá» mÃ¡y bay.
        // KhÃ´ng cÃ³ radio technology cÅ©ng cÃ³ thá» do máº¥t sÃ³ng/khÃ´ng cÃ³ SIM.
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
        ZStack {
            Circle()
                .trim(from: 0.125, to: 0.875)
                .stroke(Color.primary.opacity(0.16),
                        style: StrokeStyle(lineWidth: 3, lineCap: .round))
                .rotationEffect(.degrees(90))

            if let level = status.batteryLevel {
                Circle()
                    .trim(from: 0.125, to: 0.125 + 0.75 * level)
                    .stroke(batteryColor,
                            style: StrokeStyle(lineWidth: 3, lineCap: .round))
                    .rotationEffect(.degrees(90))
            }

            // Wi-Fi / LTE / X ÄÆ°á»£c dá»ch lÃªn gáº§n tÃ¢m vÃ²ng cung
            networkSymbol
                .frame(width: 27, height: 21)
                .offset(y: 2)

            // Huy hiá»u pin nhá», ná»n Äáº·c che kÃ­n cung phÃ­a sau
            Text(batteryText)
                .font(.system(size: 9.5, weight: .bold, design: .rounded))
                .monospacedDigit()
                .foregroundStyle(.primary)
                .frame(width: 20, height: 20)
                .background(Circle().fill(Color(uiColor: .systemBackground)))
                .overlay(Circle().stroke(batteryColor, lineWidth: 1.6))
                .position(x: 22, y: 1)
                .zIndex(2)

            if status.isAirplaneModeLikely {
                Image(systemName: "airplane")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(.primary)
                    .position(x: 25, y: 49)
            } else {
                SignZDotArc(size: 2.8)
                    .frame(width: 50, height: 50)
                    .allowsHitTesting(false)
            }
        }
        .frame(width: 50, height: 50)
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
        case .cellular: network = "Máº¡ng di Äá»ng"
        case .offline: network = "KhÃ´ng cÃ³ káº¿t ná»i máº¡ng"
        }
        let mode = status.isAirplaneModeLikely ? ", cÃ³ thá» Äang báº­t cháº¿ Äá» mÃ¡y bay" : ""
        return "Pin \(batteryText) pháº§n trÄm, \(network)\(mode)"
    }
}

private struct SignZDotArc: View {
    let size: CGFloat

    // Bá»n cháº¥m theo cung trÃ²n phÃ­a dÆ°á»i.
    private let angles: [CGFloat] = [45, 75, 105, 135]

    var body: some View {
        GeometryReader { proxy in
            let centerX = proxy.size.width / 2
            let centerY = proxy.size.height / 2

            // BÃ¡n kÃ­nh lá»n hÆ¡n ÄÆ°á»ng tÃ¢m cung Äá» cháº¥m khÃ´ng cháº¡m viá»n.
            let radius = min(proxy.size.width, proxy.size.height) / 2 + 3.5

            ForEach(angles.indices, id: \.self) { index in
                let radians = angles[index] * .pi / 180
                Circle()
                    .fill(Color.primary.opacity(0.92))
                    .frame(width: size, height: size)
                    .position(
                        x: centerX + radius * cos(radians),
                        y: centerY + radius * sin(radians)
                    )
            }
        }
    }
}
