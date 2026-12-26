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
    @AppStorage("signZBatteryPercentage") private var showPercentage = true

    var body: some View {
        SignZIndicatorDrawing(
            level: status.batteryLevel,
            network: status.networkKind,
            cellularLabel: status.cellularLabel,
            showPercentage: showPercentage,
            charging: status.batteryState == .charging || status.batteryState == .full,
            lowPower: status.isLowPowerMode
        )
        .overlay(alignment: .bottomTrailing) {
            if status.isVPNActive {
                Image(systemName: "lock.shield.fill")
                    .font(.system(size: 9, weight: .semibold))
                    .foregroundStyle(.green)
                    .offset(x: 6, y: 5)
                    .accessibilityHidden(true)
            }
        }
        .accessibilityLabel(accessibilityText)
    }

    private var accessibilityText: String {
        let battery = status.batteryLevel.map { "Pin \(Int(($0 * 100).rounded())) pháº§n trÄm" } ?? "ChÆ°a rÃµ má»©c pin"
        let network: String
        switch status.networkKind {
        case .wifi: network = "Wi-Fi"
        case .cellular: network = "Máº¡ng di Äá»ng"
        case .offline: network = "KhÃ´ng cÃ³ káº¿t ná»i máº¡ng"
        }
        return "\(battery), \(network)"
    }
}

private struct SignZIndicatorDrawing: View {
    let level: Double?
    let network: SignZStatusMonitor.NetworkKind
    var cellularLabel = "LTE"
    var showPercentage = true
    var charging = false
    var lowPower = false

    private var ringColor: Color {
        if charging { return .green }
        if lowPower { return .orange }
        if let level, level <= 0.20 { return Color(red: 0.95, green: 0.20, blue: 0.32) }
        return .primary
    }

    var body: some View {
        ZStack {
            SignZSplitArc(progress: 1)
                .stroke(Color.primary.opacity(0.12), style: StrokeStyle(lineWidth: 3, lineCap: .round))
            if let level, level > 0 {
                SignZSplitArc(progress: min(max(level, 0), 1))
                    .stroke(ringColor, style: StrokeStyle(lineWidth: 3, lineCap: .round))
            }
            networkIcon
                .position(x: 24, y: 24)
            if showPercentage, let level {
                Text("\(Int((min(max(level, 0), 1) * 100).rounded()))")
                    .font(.system(size: 10, weight: .heavy, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(.primary)
                    .fixedSize()
                    .position(x: 24, y: 5.5)
            }
            ForEach(0..<4) { index in
                let points: [CGPoint] = [CGPoint(x: 12, y: 42), CGPoint(x: 20, y: 46),
                                         CGPoint(x: 28, y: 46), CGPoint(x: 36, y: 42)]
                Circle()
                    .fill(Color.primary)
                    .frame(width: 4.3, height: 4.3)
                    .position(points[index])
            }
        }
        .frame(width: 48, height: 50)
        .accessibilityElement(children: .ignore)
    }

    @ViewBuilder private var networkIcon: some View {
        switch network {
        case .wifi:
            Image(systemName: "wifi")
                .font(.system(size: 19, weight: .semibold))
                .foregroundStyle(.primary)
        case .cellular:
            Text(cellularLabel)
                .font(.system(size: 10, weight: .heavy, design: .rounded))
                .foregroundStyle(.primary)
        case .offline:
            Image(systemName: "xmark")
                .font(.system(size: 12, weight: .bold))
                .foregroundStyle(.secondary)
        }
    }
}

/// Two arcs leave room for the percentage above and the dots below.
private struct SignZSplitArc: Shape {
    var progress: Double
    var animatableData: Double {
        get { progress }
        set { progress = newValue }
    }

    func path(in rect: CGRect) -> Path {
        let center = CGPoint(x: rect.midX, y: 24)
        let radius: CGFloat = 21
        let amount = min(max(progress, 0), 1) * 160
        var path = Path()
        for (start, offset) in [(150.0, 0.0), (310.0, 80.0)] {
            let length = min(max(amount - offset, 0), 80)
            guard length > 0 else { continue }
            let steps = max(1, Int(ceil(length)))
            for step in 0...steps {
                let angle = (start + length * Double(step) / Double(steps)) * .pi / 180
                let point = CGPoint(x: center.x + radius * CGFloat(cos(angle)),
                                    y: center.y + radius * CGFloat(sin(angle)))
                if step == 0 { path.move(to: point) } else { path.addLine(to: point) }
            }
        }
        return path
    }
}

/// Add this row to a settings screen to control the live indicator.
struct SignZBatteryPercentageToggle: View {
    @AppStorage("signZBatteryPercentage") private var showPercentage = true

    var body: some View {
        Toggle("Battery Percentage", isOn: $showPercentage)
            .font(.system(size: 13, weight: .medium))
            .tint(.green)
            .padding(.horizontal, 12)
            .padding(.vertical, 5)
            .background(.ultraThinMaterial, in: Capsule())
            .overlay(Capsule().strokeBorder(Color.primary.opacity(0.08), lineWidth: 1))
    }
}

/// Fixed values make it easy to compare the design with the reference images.
struct SignZStatusIndicatorDemo: View {
    @AppStorage("signZBatteryPercentage") private var showPercentage = true

    var body: some View {
        VStack(spacing: 34) {
            HStack(spacing: 36) {
                sample(0.50)
                sample(0.16)
            }
            SignZBatteryPercentageToggle()
                .frame(width: 200)
        }
        .padding(36)
        .background(Color(white: 0.89))
        .preferredColorScheme(.light)
    }

    private func sample(_ level: Double) -> some View {
        SignZIndicatorDrawing(level: level, network: .wifi, showPercentage: showPercentage)
            .scaleEffect(1.6)
            .frame(width: 77, height: 80)
    }
}

struct SignZStatusIndicatorDemo_Previews: PreviewProvider {
    static var previews: some View {
        SignZStatusIndicatorDemo()
            .previewLayout(.sizeThatFits)
    }
}
