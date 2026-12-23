//
//  CertificatesCellView.swift
//  SignZ
//

import SwiftUI
import NimbleViews

struct CertificatesCellView: View {
    @ObservedObject var cert: CertificatePair
    @State private var data: Certificate?

    var onSelect: () -> Void = {}
    var onInfo: () -> Void = {}
    var onRename: () -> Void = {}
    var onDelete: () -> Void = {}

    private var certificateName: String {
        let baseName = cert.nickname ?? data?.Name ?? .localized("Unknown")
        let hasGetTaskAllow = (data?.Entitlements?["get-task-allow"]?.value as? Bool) == true
        return hasGetTaskAllow ? "🐞 \(baseName)" : baseName
    }

    private func daysRemaining(at date: Date) -> Int? {
        guard let expiration = cert.expiration else { return nil }

        // Count complete 24-hour periods remaining. This avoids counting
        // an extra calendar day when the certificate expires later in the day.
        let remainingSeconds = expiration.timeIntervalSince(date)
        guard remainingSeconds > 0 else { return 0 }
        return Int(remainingSeconds / 86_400)
    }

    private func isExpired(at date: Date) -> Bool {
        guard let expiration = cert.expiration else { return false }
        return expiration <= date
    }

    private func badgeColor(isExpired: Bool) -> Color {
        if cert.revoked == true || isExpired { return .red }
        return Color(red: 0.12, green: 0.39, blue: 0.92)
    }

    var body: some View {
        TimelineView(.periodic(from: .now, by: 60)) { context in
            HStack(spacing: 7) {
            HStack(spacing: 8) {
                Text(certificateName)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(.primary)
                    .lineLimit(1)
                    .frame(maxWidth: .infinity, alignment: .leading)

                if let days = daysRemaining(at: context.date) {
                    let expired = isExpired(at: context.date)
                    Text(expired ? "!" : "\(max(0, days))")
                        .font(.system(size: 12, weight: .bold, design: .rounded))
                        .foregroundStyle(badgeColor(isExpired: expired))
                        .frame(width: 30, height: 30)
                        .overlay {
                            Circle()
                                .strokeBorder(badgeColor(isExpired: expired), lineWidth: 1.8)
                        }
                        .accessibilityLabel(
                            expired
                                ? .localized("Expired")
                                : String(format: .localized("%lld days remaining"), Int64(max(0, days)))
                        )
            }
            }
            .contentShape(Rectangle())
            .onTapGesture(perform: onSelect)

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
        .padding(.horizontal, 8)
        .padding(.vertical, 3)
        .frame(minHeight: 40)
        .frame(maxWidth: .infinity)
            .task(id: cert.objectID) {
                data = Storage.shared.getProvisionFileDecoded(for: cert)
            }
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
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(color)
                .frame(width: 28, height: 30)
                .contentShape(Rectangle())
        }
        .buttonStyle(.borderless)
        .accessibilityLabel(accessibility)
    }
}
