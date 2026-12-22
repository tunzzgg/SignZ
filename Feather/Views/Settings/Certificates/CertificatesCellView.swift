//
//  CertificatesCellView.swift
//  SignZ
//

import SwiftUI
import NimbleViews

struct CertificatesCellView: View {
    @ObservedObject var cert: CertificatePair
    @State private var data: Certificate?
    private let onInfo: () -> Void

    init(cert: CertificatePair, onInfo: @escaping () -> Void = {}) {
        self._cert = ObservedObject(wrappedValue: cert)
        self.onInfo = onInfo
    }

    private var certificateTitle: String {
        let baseTitle = cert.nickname ?? data?.Name ?? .localized("Unknown")
        let hasGetTaskAllow = (data?.Entitlements?["get-task-allow"]?.value as? Bool) == true
        return hasGetTaskAllow ? "🐞 \(baseTitle)" : baseTitle
    }

    private var remainingDaysCount: Int? {
        guard let expiration = cert.expiration else { return nil }
        let startOfNow = Calendar.current.startOfDay(for: .now)
        let startOfExpiration = Calendar.current.startOfDay(for: expiration)
        let days = Calendar.current.dateComponents([.day], from: startOfNow, to: startOfExpiration).day ?? 0
        return max(0, days)
    }

    private var remainingDaysText: String {
        guard let remainingDaysCount else { return "—" }
        return "\(remainingDaysCount)"
    }

    private var badgeColor: Color {
        if cert.revoked { return .red }
        guard let expiration = cert.expiration else { return .secondary }
        return expiration.expirationInfo().color
    }

    private var daysAccessibilityLabel: String {
        guard let remainingDaysCount else {
            return .localized("Expiration unknown")
        }
        return String(format: .localized("%d days remaining"), remainingDaysCount)
    }

    var body: some View {
        HStack(spacing: 10) {
            Text(certificateTitle)
                .font(.system(size: 16, weight: .semibold))
                .lineLimit(1)
                .foregroundStyle(.primary)

            Spacer(minLength: 6)

            Text(remainingDaysText)
                .font(.system(size: 13, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
                .frame(width: 34, height: 34)
                .background(badgeColor, in: Circle())
                .accessibilityLabel(daysAccessibilityLabel)

            Button(action: onInfo) {
                Image(systemName: "exclamationmark")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(Color.accentColor)
                    .frame(width: 30, height: 30)
                    .background(Color.accentColor.opacity(0.10), in: Circle())
                    .overlay {
                        Circle().strokeBorder(Color.accentColor.opacity(0.25), lineWidth: 1)
                    }
            }
            .buttonStyle(.borderless)
            .accessibilityLabel(.localized("Get Info"))
        }
        .frame(maxWidth: .infinity, minHeight: 48)
        .contentShape(Rectangle())
        .task(id: ObjectIdentifier(cert)) {
            data = Storage.shared.getProvisionFileDecoded(for: cert)
        }
    }
}
