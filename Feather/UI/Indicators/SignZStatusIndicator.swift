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
            Task { @MainActor [weak self] in self?.networkKind = kind }
        }
        pathMonitor.start(queue: monitorQueue)
    }

    deinit { pathMonitor.cancel() }

    private func observeSystemChanges() {
        let center = NotificationCenter.default
        center.addObserver(forName: UIDevice.batteryLevelDidChangeNotification, object: nil, queue: .main) { [weak self] _ in
            Task { @MainActor in self?.refreshBattery() }
        }
        center.addObserver(forName: UIDevice.batteryStateDidChangeNotification, object: nil, queue: .main) { [weak self] _ in
            Task { @MainActor in self?.refreshBattery() }
        }
        // ProcessInfo.powerStateDidChangeNotification is unavailable in some SDKs.
        // Re-read Low Power Mode when the app returns to the foreground.
        center.addObserver(forName: UIApplication.didBecomeActiveNotification, object: nil, queue: .main) { [weak self] _ in
            Task { @MainActor in
                self?.refreshBattery()
                self?.refreshPowerMode()
                self?.refreshRadioTechnology()
            }
        }
        center.addObserver(forName: NSNotification.Name.CTServiceRadioAccessTechnologyDidChange, object: nil, queue: .main) { [weak self] _ in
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
        guard let technology = telephonyInfo.serviceCurrentRadioAccessTechnology?.values.first else { return }
        if technology == CTRadioAccessTechnologyLTE {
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
        return "\(Int((level * 100).rounded(.down)))"
    }

    var body: some View {
        VStack(spacing: -1) {
            ZStack {
                // Only the live battery arc is drawn; no grey remainder/track.
                if let level = status.batteryLevel {
                    Circle()
                        .trim(from: 0.125, to: 0.125 + 0.75 * level)
                        .stroke(batteryColor, style: StrokeStyle(lineWidth: 3.6, lineCap: .round))
                        .rotationEffect(.degrees(90))
                }

                VStack(spacing: 2) {
                    // Percentage sits at the top centre, inside the arc.
                    Text(batteryText)
                        .font(.system(size: 13, weight: .bold, design: .rounded))
                        .monospacedDigit()
                        .foregroundStyle(batteryColor)
                        .frame(height: 16)
                        .offset(y: -3)

                    networkSymbol
                        .frame(height: 19)
                        .offset(y: -1)
                }
                .offset(y: 1)
            }
            .frame(width: 46, height: 46)

            // SIM 1 and SIM 2 dot arcs. iOS does not expose per-SIM signal bars publicly.
            VStack(spacing: 1) {
                SignZDotArc(size: 3.2)
                SignZDotArc(size: 2.7).opacity(0.72)
            }
            .padding(.top, 0)
        }
        .frame(width: 54, height: 62)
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
                .font(.system(size: 16, weight: .bold))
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
        return "Pin \(batteryText) phần trăm, \(network)"
    }
}

private struct SignZDotArc: View {
    let size: CGFloat
    private let verticalOffsets: [CGFloat] = [0, 2.0, 3.0, 2.0, 0]

    var body: some View {
        HStack(spacing: 4.2) {
            ForEach(0..<5, id: \.self) { index in
                Circle()
                    .fill(Color.primary.opacity(0.92))
                    .frame(width: size, height: size)
                    .offset(y: verticalOffsets[index])
            }
        }
        .frame(height: size + 3)
    }
}
