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

            Task { @MainActor [weak self] in
                self?.networkKind = kind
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

        // Re-read system values whenever the app returns to the foreground.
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
        // Do not subtract a guessed correction: it caused the indicator to
        // disagree with the device status bar. Round the public UIKit value.
        batteryLevel = level >= 0 ? min(max(Double(level), 0), 1) : nil
        batteryState = UIDevice.current.batteryState
    }

    private func refreshPowerMode() {
        isLowPowerMode = ProcessInfo.processInfo.isLowPowerModeEnabled
    }

    private func refreshRadioTechnology() {
        guard let technology = telephonyInfo.serviceCurrentRadioAccessTechnology?.values.first else {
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

struct SignZStatusIndicator: View {
    @StateObject private var status = SignZStatusMonitor()

    private var batteryColor: Color {
        // Charging green takes priority over Low Power Mode yellow.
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
        VStack(spacing: -7) {
            ZStack {
                // Faint complete track below the live battery arc.
                Circle()
                    .trim(from: 0.125, to: 0.875)
                    .stroke(
                        Color.primary.opacity(0.14),
                        style: StrokeStyle(lineWidth: 3.5, lineCap: .round)
                    )
                    .rotationEffect(.degrees(90))

                // Battery arc: green while charging, yellow in Low Power Mode.
                if let level = status.batteryLevel {
                    Circle()
                        .trim(from: 0.125, to: 0.125 + 0.75 * level)
                        .stroke(
                            batteryColor,
                            style: StrokeStyle(lineWidth: 3.5, lineCap: .round)
                        )
                        .rotationEffect(.degrees(90))
                }

                // Wi-Fi / cellular state stays centered inside the ring.
                networkSymbol
                    .frame(width: 28, height: 22)
                    .offset(y: 7)

                // Put the percentage directly over the top of the arc.
                // Its background masks the arc underneath the digits.
                Text(batteryText)
                    .font(.system(size: 13, weight: .bold, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(.primary)
                    .padding(.horizontal, 3)
                    .frame(height: 17)
                    .background(Color(uiColor: .systemBackground))
                    .fixedSize()
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                    .offset(y: 1)
            }
            .frame(width: 48, height: 48)

            // Seven dots follow the lower half of the same circular outline.
            SignZDotArc(size: 3.1)
                .frame(width: 43, height: 13)
                .offset(y: -2)
        }
        .frame(width: 56, height: 54, alignment: .top)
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
        case .cellular: network = "Máº¡ng di Äá»ng"
        case .offline: network = "KhÃ´ng cÃ³ káº¿t ná»i máº¡ng"
        }
        return "Pin \(batteryText) pháº§n trÄm, \(network)"
    }
}

private struct SignZDotArc: View {
    let size: CGFloat

    // Raised end dots and a shallow lower curve visually join the upper ring.
    private let positions: [(x: CGFloat, y: CGFloat)] = [
        (-18, 0), (-12, 4), (-6, 7), (0, 8), (6, 7), (12, 4), (18, 0)
    ]

    var body: some View {
        GeometryReader { proxy in
            ForEach(positions.indices, id: \.self) { index in
                Circle()
                    .fill(Color.primary.opacity(0.92))
                    .frame(width: size, height: size)
                    .position(
                        x: proxy.size.width / 2 + positions[index].x,
                        y: 1 + positions[index].y
                    )
            }
        }
    }
}
