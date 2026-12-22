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
        let startOfNow = Calendar.current.startOfDay(for: .now)
        let startOfExpiration = Calendar.current.startOfDay(for: expiration)
        let days = Calendar.current.dateComponents([.day], from: startOfNow, to: startOfExpiration).day ?? 0
        return max(0, days)
    }

    private var isExpired: Bool {
        guard let expiration = cert.expiration else { return false }
        return expiration <= .now
    }

    private var badgeColor: Color {
        (cert.revoked || isExpired)
            ? .red
            : Color(red: 0.12, green: 0.39, blue: 0.92)
    }

    var body: some View {
        HStack(spacing: 8) {
            Text(certificateName)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(.primary)
                .lineLimit(1)
                .frame(maxWidth: .infinity, alignment: .leading)

            if let days = daysRemaining {
                Text(isExpired ? "!" : "\(days)")
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .foregroundStyle(badgeColor)
                    .frame(width: 38, height: 38)
                    .background(Circle().fill(Color.clear))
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

            actionButton(
                systemName: "trash",
                accessibility: .localized("Delete"),
                color: .red,
                action: onDelete
            )
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 7)
        .frame(minHeight: 54)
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
                .frame(width: 30, height: 34)
                .contentShape(Rectangle())
        }
        .buttonStyle(.borderless)
        .accessibilityLabel(accessibility)
    }
}
