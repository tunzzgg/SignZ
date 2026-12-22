//
//  CertificatesCellView.swift
//  SignZ
//

import SwiftUI
import NimbleViews

struct CertificatesCellView: View {
    @ObservedObject var cert: CertificatePair
    @State private var data: Certificate?

    var onInfo: () -> Void = {}
    var onRename: () -> Void = {}
    var onDelete: () -> Void = {}

    private var certificateName: String {
        let baseName = cert.nickname ?? data?.Name ?? .localized("Unknown")
        let hasGetTaskAllow = (data?.Entitlements?["get-task-allow"]?.value as? Bool) == true
        return hasGetTaskAllow ? "🐞 \(baseName)" : baseName
    }

    private var daysRemaining: Int? {
        guard let expiration = cert.expiration else { return nil }
        let startOfToday = Calendar.current.startOfDay(for: .now)
        let expirationDay = Calendar.current.startOfDay(for: expiration)
        let days = Calendar.current.dateComponents([.day], from: startOfToday, to: expirationDay).day ?? 0
        return max(0, days)
    }

    private var isExpired: Bool {
        guard let expiration = cert.expiration else { return false }
        return expiration <= .now
    }

    private var badgeColor: Color {
        (cert.revoked == true || isExpired)
            ? .red
            : Color(red: 0.12, green: 0.39, blue: 0.92)
    }

    var body: some View {
        HStack(spacing: 7) {
            Text(certificateName)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(.primary)
                .lineLimit(1)
                .frame(maxWidth: .infinity, alignment: .leading)

            if let days = daysRemaining {
                Text(isExpired ? "!" : "\(days)")
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .foregroundStyle(badgeColor)
                    .frame(width: 36, height: 36)
                    .overlay {
                        Circle()
                            .strokeBorder(badgeColor, lineWidth: 2)
                    }
                    .accessibilityLabel(
                        isExpired
                            ? .localized("Expired")
                            : String(format: .localized("%lld days remaining"), Int64(days))
                    )
            }

            actionButton(
                systemName: "info",
                accessibility: .localized("Get Info"),
                action: onInfo
            )

            actionButton(
                systemName: "pencil",
                accessibility: .localized("Change Nickname"),
                action: onRename
            )

            if cert.isDefault != true {
                actionButton(
                    systemName: "trash",
                    accessibility: .localized("Delete"),
                    color: .red,
                    action: onDelete
                )
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .frame(minHeight: 52)
        .frame(maxWidth: .infinity)
        .contentShape(Rectangle())
        .task(id: cert.objectID) {
            data = Storage.shared.getProvisionFileDecoded(for: cert)
        }
    }

    private func actionButton(
        systemName: String,
        accessibility: String,
        color: Color = .accentColor,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(color)
                .frame(width: 29, height: 34)
                .contentShape(Rectangle())
        }
        .buttonStyle(.borderless)
        .accessibilityLabel(accessibility)
    }
}
