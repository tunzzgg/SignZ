import SwiftUI
import UIKit
import Network
import CoreTelephony

/// Public-API-only battery and network indicator for the SignZ tab rail.
/// iOS does not expose a reliable public API for per-SIM signal strength or
/// exact cellular radio generation, so cellular is represented as LTE.
@MainActor
final class SignZStatusMonitor: ObservableObject {
    enum NetworkKind {
        case wifi
        case cellular
        case offline
    }

    @Published private(set) var batteryLevel: Double = 1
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
        // iOS does not expose ProcessInfo.powerStateDidChangeNotification.
        // Refresh the Low Power Mode state whenever the app becomes active.
        center.addObserver(
            forName: UIApplication.didBecomeActiveNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor in self?.refreshPowerMode() }
        }
        center.addObserver(
            forName: NSNotification.Name.CTServiceRadioAccessTechnologyDidChange,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor in self?.refreshRadioTechnology() }
        }
    }

    private func refreshRadioTechnology() {
        guard let technology = telephonyInfo.serviceCurrentRadioAccessTechnology?.values.first else {
            return
        }

        if technology == CTRadioAccessTechnologyLTE ||
            technology == CTRadioAccessTechnologyNRNSA ||
            technology == CTRadioAccessTechnologyNR {
            cellularLabel = "LTE"
        } else if technology == CTRadioAccessTechnologyWCDMA ||
                    technology == CTRadioAccessTechnologyHSDPA ||
                    technology == CTRadioAccessTechnologyHSUPA ||
                    technology == CTRadioAccessTechnologyCDMA1x ||
                    technology == CTRadioAccessTechnologyCDMAEVDORev0 ||
                    technology == CTRadioAccessTechnologyCDMAEVDORevA ||
                    technology == CTRadioAccessTechnologyCDMAEVDORevB ||
                    technology == CTRadioAccessTechnologyeHRPD {
            cellularLabel = "3G"
        } else {
            cellularLabel = "3G"
        }
    }

    private func refreshBattery() {
        let level = UIDevice.current.batteryLevel
        if level >= 0 {
            batteryLevel = min(max(Double(level), 0), 1)
        }
    }

    private func refreshPowerMode() {
        isLowPowerMode = ProcessInfo.processInfo.isLowPowerModeEnabled
    }
}

struct SignZStatusIndicator: View {
    @StateObject private var status = SignZStatusMonitor()

    private let arcStart: CGFloat = 0.125
    private let arcLength: CGFloat = 0.75

    private var batteryColor: Color {
        status.isLowPowerMode
            ? Color(red: 0.96, green: 0.72, blue: 0.16)
            : Color.primary
    }

    var body: some View {
        VStack(spacing: -1) {
            ZStack {
                // Pale remaining arc, matching the reference design.
                Circle()
                    .trim(from: arcStart, to: arcStart + arcLength)
                    .stroke(
                        Color.primary.opacity(0.14),
                        style: StrokeStyle(lineWidth: 3.6, lineCap: .round)
                    )
                    .rotationEffect(.degrees(90))

                // The active battery segment grows/shrinks with the real level.
                Circle()
                    .trim(from: arcStart, to: arcStart + arcLength * status.batteryLevel)
                    .stroke(
                        batteryColor,
                        style: StrokeStyle(lineWidth: 3.6, lineCap: .round)
                    )
                    .rotationEffect(.degrees(90))

                VStack(spacing: 1) {
                    Text("\(Int((status.batteryLevel * 100).rounded()))")
                        .font(.system(size: 13, weight: .bold, design: .rounded))
                        .monospacedDigit()
                        .foregroundStyle(.primary)
                        .offset(y: -1)

                    networkSymbol
                        .frame(height: 19)
                        .offset(y: 1)
                }
                .offset(y: -1)
            }
            .frame(width: 46, height: 46)

            // Five dots form the lower half of the circular motif.
            DotArc(count: 5, size: 3.2)
                .padding(.top, 0)
        }
        .frame(width: 52, height: 60)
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
        return "Pin \(Int((status.batteryLevel * 100).rounded())) pháº§n trÄm, \(network)"
    }
}

private struct DotArc: View {
    let count: Int
    let size: CGFloat

    // A shallow U curve, with the middle dots slightly lower.
    private let offsets: [CGFloat] = [0, 2.0, 3.0, 2.0, 0]

    var body: some View {
        HStack(spacing: 4.2) {
            ForEach(0..<count, id: \.self) { index in
                Circle()
                    .fill(Color.primary.opacity(0.92))
                    .frame(width: size, height: size)
                    .offset(y: offsets[index % offsets.count])
            }
        }
        .frame(height: size + 3)
    }
}
