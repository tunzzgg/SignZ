
//
//  CertificatesCellView.swift
//  SignZ
//

import SwiftUI
import NimbleViews

enum CertificateCellLayout {
    case horizontal
    case vertical
}

struct CertificatesCellView: View {

    @ObservedObject var cert: CertificatePair
    @State private var data: Certificate?

    var layout: CertificateCellLayout = .horizontal

    var onSelect: () -> Void = {}
    var onInfo: () -> Void = {}
    var onRename: () -> Void = {}
    var onDelete: () -> Void = {}

    private let blue = Color(
        red: 0.12,
        green: 0.39,
        blue: 0.92
    )

    private var certificateName: String {
        let baseName =
            cert.nickname ?? data?.Name ?? .localized("Unknown")

        let hasGetTaskAllow =
            (data?.Entitlements?["get-task-allow"]?.value as? Bool) == true

        return hasGetTaskAllow ? "🐞 \(baseName)" : baseName
    }

    private func daysRemaining(at date: Date) -> Int? {
        guard let expiration = cert.expiration else {
            return nil
        }

        let remaining = expiration.timeIntervalSince(date)

        guard remaining > 0 else {
            return 0
        }

        return Int(remaining / 86_400)
    }

    private func isExpired(at date: Date) -> Bool {
        guard let expiration = cert.expiration else {
            return false
        }

        return expiration <= date
    }

    private func badgeColor(expired: Bool) -> Color {
        if cert.revoked == true || expired {
            return .red
        }

        return blue
    }

    var body: some View {
        TimelineView(.periodic(from: .now, by: 60)) { context in

            Group {
                if layout == .vertical {
                    verticalLayout(date: context.date)
                } else {
                    horizontalLayout(date: context.date)
                }
            }
            .task(id: cert.objectID) {
                data = Storage.shared.getProvisionFileDecoded(for: cert)
            }
        }
    }

    // MARK: - Horizontal Layout

    @ViewBuilder
    private func horizontalLayout(date: Date) -> some View {

        HStack(spacing: 7) {

            certificateNameView
                .contentShape(Rectangle())
                .onTapGesture(perform: onSelect)

            expirationBadge(date: date)

            actionButton(
                "info",
                accessibility: .localized("Get Info"),
                action: onInfo
            )

            actionButton(
                "pencil",
                accessibility: .localized("Change Nickname"),
                action: onRename
            )

            if cert.isDefault != true {
                actionButton(
                    "trash",
                    accessibility: .localized("Delete"),
                    color: .red,
                    action: onDelete
                )
            }
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .frame(minHeight: 42)
    }

    // MARK: - Vertical Layout

    @ViewBuilder
    private func verticalLayout(date: Date) -> some View {

        VStack(spacing: 9) {

            certificateNameView
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)
                .contentShape(Rectangle())
                .onTapGesture(perform: onSelect)

            expirationBadge(date: date)

            actionButton(
                "info",
                accessibility: .localized("Get Info"),
                action: onInfo
            )

            actionButton(
                "pencil",
                accessibility: .localized("Change Nickname"),
                action: onRename
            )

            if cert.isDefault != true {
                actionButton(
                    "trash",
                    accessibility: .localized("Delete"),
                    color: .red,
                    action: onDelete
                )
            }

        }
        .padding(.vertical, 10)
        .padding(.horizontal, 5)
        .frame(maxWidth: .infinity)
    }

    // MARK: - Certificate Name

    private var certificateNameView: some View {
        Text(certificateName)
            .font(.system(size: 13, weight: .semibold))
            .foregroundStyle(.primary)
            .lineLimit(layout == .vertical ? 2 : 1)
            .minimumScaleFactor(0.75)
            .frame(
                maxWidth: .infinity,
                alignment: layout == .vertical ? .center : .leading
            )
    }

    // MARK: - Expiration Badge

    @ViewBuilder
    private func expirationBadge(date: Date) -> some View {

        if let days = daysRemaining(at: date) {

            let expired = isExpired(at: date)
            let color = badgeColor(expired: expired)

            Text(expired ? "!" : "\(max(0, days))")
                .font(
                    .system(
                        size: 12,
                        weight: .bold,
                        design: .rounded
                    )
                )
                .foregroundStyle(color)
                .frame(width: 30, height: 30)
                .overlay {
                    Circle()
                        .stroke(color, lineWidth: 1.8)
                }
                .accessibilityLabel(
                    expired
                        ? .localized("Expired")
                        : String(
                            format: .localized("%lld days remaining"),
                            Int64(max(0, days))
                        )
                )
        }
    }

    // MARK: - Action Button

    private func actionButton(
        _ systemName: String,
        accessibility: String,
        color: Color = Color(
            red: 0.12,
            green: 0.39,
            blue: 0.92
        ),
        action: @escaping () -> Void
    ) -> some View {

        Button(action: action) {
            Image(systemName: systemName)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(color)
                .frame(width: 32, height: 32)
                .contentShape(Rectangle())
        }
        .buttonStyle(.borderless)
        .accessibilityLabel(accessibility)
    }
}
