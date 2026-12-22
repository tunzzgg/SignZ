//
//  CertificatesCellView.swift
//  SignZ
//

import SwiftUI
import NimbleViews

struct CertificatesCellView: View {
    @State private var data: Certificate?
    @ObservedObject var cert: CertificatePair
    let onInfo: () -> Void

    init(cert: CertificatePair, onInfo: @escaping () -> Void) {
        self._cert = ObservedObject(wrappedValue: cert)
        self.onInfo = onInfo
    }

    private var certificateTitle: String {
        var title = cert.nickname ?? data?.Name ?? .localized("Unknown")
        if let getTaskAllow = data?.Entitlements?["get-task-allow"]?.value as? Bool,
           getTaskAllow {
            title = "🐞 " + title
        }
        return title
    }

    private var remainingDays: String {
        guard let expiration = cert.expiration else { return "—" }
        return "\(max(0, Int(expiration.timeIntervalSinceNow / 86_400)))"
    }

    private var badgeColor: Color {
        if cert.revoked == true { return .red }
        guard let expiration = cert.expiration else { return .secondary }
        return expiration.expirationInfo().color
    }

    var body: some View {
        HStack(spacing: 10) {
            Text(certificateTitle)
                .font(.system(size: 16, weight: .semibold))
                .lineLimit(1)
                .foregroundStyle(.primary)

            Spacer(minLength: 6)

            Text(remainingDays)
                .font(.system(size: 13, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
                .frame(width: 34, height: 34)
                .background(badgeColor, in: Circle())
                .accessibilityLabel("Còn \(remainingDays) ngày")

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
            .buttonStyle(.plain)
            .accessibilityLabel(.localized("Get Info"))
        }
        .frame(maxWidth: .infinity, minHeight: 48)
        .contentShape(Rectangle())
        .onAppear {
            data = Storage.shared.getProvisionFileDecoded(for: cert)
        }
    }
}
