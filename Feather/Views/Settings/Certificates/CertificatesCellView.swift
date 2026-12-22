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

    private var daysRemaining: Int? {
        guard let expiration = cert.expiration else { return nil }
        let today = Calendar.current.startOfDay(for: .now)
        let expirationDay = Calendar.current.startOfDay(for: expiration)
        return Calendar.current.dateComponents([.day], from: today, to: expirationDay).day
    }

    private var isExpired: Bool {
        guard let expiration = cert.expiration else { return false }
        return expiration <= .now
    }

    private var badgeColor: Color {
        if cert.revoked == true || isExpired {
            return .red
        }
        return Color(red: 0.12, green: 0.39, blue: 0.92)
    }

    var body: some View {
        HStack(spacing: 7) {
            HStack(spacing: 8) {
                Text(certificateName)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(.primary)
                    .lineLimit(1)
                    .frame(maxWidth: .infinity, alignment: .leading)

                if let days = daysRemaining {
                    Text(isExpired ? "!" : "\(max(0, days))")
                        .font(.system(size: 12, weight: .bold, design: .rounded))
                        .foregroundStyle(badgeColor)
                        .frame(width: 30, height: 30)
                        .overlay {
                            Circle()
                                .strokeBorder(badgeColor, lineWidth: 1.8)
                        }
                        .accessibilityLabel(
                            isExpired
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
