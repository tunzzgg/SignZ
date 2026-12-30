
//
//  SettingsView.swift
//  SignZ
//

import SwiftUI
import NimbleViews
import UIKit
import Darwin
import IDeviceSwift

struct SettingsView: View {

    @AppStorage("feather.selectedCert")
    private var _storedSelectedCert: Int = 0

    @State private var _currentIcon: String? =
        UIApplication.shared.alternateIconName

    @FetchRequest(
        entity: CertificatePair.entity(),
        sortDescriptors: [
            NSSortDescriptor(
                keyPath: \CertificatePair.date,
                ascending: false
            )
        ],
        animation: .snappy
    )
    private var _certificates: FetchedResults<CertificatePair>

    @Environment(\.colorScheme)
    private var colorScheme

    private var selectedCertificate: CertificatePair? {
        guard _storedSelectedCert >= 0,
              _storedSelectedCert < _certificates.count else {
            return nil
        }

        return _certificates[_storedSelectedCert]
    }

    var body: some View {

        NBNavigationView(.localized("Cài Đặt")) {

            ScrollView(showsIndicators: false) {

                VStack(alignment: .trailing, spacing: 17) {

                    // MARK: Title

                    Text(.localized("Cài Đặt"))
                        .font(.system(size: 25, weight: .bold))
                        .frame(maxWidth: .infinity, alignment: .trailing)
                        .padding(.top, 8)

                    // MARK: General

                    glassGroup {

                        HStack(spacing: 9) {

                            aboutButton

                            appearanceButton

                            iconButton
                        }

                        HStack {
                            Spacer(minLength: 0)
                            udidButton
                        }
                    }

                    // MARK: Certificates

                    sectionTitle("Chứng Chỉ")

                    glassGroup {

                        if let cert = selectedCertificate {

                            CertificatesCellView(cert: cert)
                                .font(.system(size: 10))
                                .frame(maxWidth: .infinity)
                        } else {

                            Image(systemName: "shield.slash")
                                .font(.system(size: 18))
                                .foregroundStyle(.secondary)
                                .frame(maxWidth: .infinity)
                                .frame(height: 38)
                        }

                        NavigationLink(
                            destination: CertificatesView()
                        ) {
                            Image(systemName: "checkmark.seal")
                                .font(.system(size: 18, weight: .medium))
                                .foregroundStyle(Color.accentColor)
                                .frame(width: 42, height: 42)
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("Chứng Chỉ")
                    }

                    // MARK: Features

                    sectionTitle("Tính Năng")

                    glassGroup {

                        HStack(spacing: 9) {

                            configurationButton

                            archiveButton

                            installationButton

                            resetButton
                        }
                    }

                    Spacer(minLength: 8)
                }
                .padding(.horizontal, 12)
                .padding(.top, 8)
                .padding(.bottom, 25)
            }
            .background(Color.clear)
            .modifier(SignZTransparentSettingsBackground())
        }
        .background(Color.clear)
    }

    // MARK: - Navigation Buttons

    private var aboutButton: some View {
        NavigationLink(destination: AboutView()) {
            FRAppIconView(size: 19)
                .frame(width: 42, height: 42)
                .modifier(SignZIconGlass())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Giới Thiệu SignZ")
    }

    private var appearanceButton: some View {
        NavigationLink(destination: AppearanceView()) {
            Image(systemName: "paintbrush")
                .font(.system(size: 18, weight: .medium))
                .foregroundStyle(Color.accentColor)
                .frame(width: 42, height: 42)
                .modifier(SignZIconGlass())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Giao Diện")
    }

    private var iconButton: some View {
        NavigationLink(
            destination: AppIconView(currentIcon: $_currentIcon)
        ) {
            Image(systemName: "app.badge")
                .font(.system(size: 18, weight: .medium))
                .foregroundStyle(Color.accentColor)
                .frame(width: 42, height: 42)
                .modifier(SignZIconGlass())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Biểu Tượng Ứng Dụng")
    }

    private var udidButton: some View {
        NavigationLink(destination: DeviceUDIDView()) {
            Image(systemName: "iphone.gen3")
                .font(.system(size: 18, weight: .medium))
                .foregroundStyle(Color.accentColor)
                .frame(width: 42, height: 42)
                .modifier(SignZIconGlass())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("UDID Thiết Bị")
    }

    private var configurationButton: some View {
        NavigationLink(destination: ConfigurationView()) {
            Image(systemName: "signature")
                .font(.system(size: 18, weight: .medium))
                .foregroundStyle(Color.accentColor)
                .frame(width: 42, height: 42)
                .modifier(SignZIconGlass())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Tùy Chọn Ký")
    }

    private var archiveButton: some View {
        NavigationLink(destination: ArchiveView()) {
            Image(systemName: "archivebox")
                .font(.system(size: 18, weight: .medium))
                .foregroundStyle(Color.accentColor)
                .frame(width: 42, height: 42)
                .modifier(SignZIconGlass())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Lưu Trữ Và Nén")
    }

    private var installationButton: some View {
        NavigationLink(destination: InstallationView()) {
            Image(systemName: "arrow.down.circle")
                .font(.system(size: 18, weight: .medium))
                .foregroundStyle(Color.accentColor)
                .frame(width: 42, height: 42)
                .modifier(SignZIconGlass())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Cài Đặt Ứng Dụng")
    }

    private var resetButton: some View {
        NavigationLink(destination: ResetView()) {
            Image(systemName: "trash")
                .font(.system(size: 17, weight: .medium))
                .foregroundStyle(.red)
                .frame(width: 42, height: 42)
                .modifier(SignZIconGlass())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Đặt Lại")
    }

    // MARK: - Glass Group

    @ViewBuilder
    private func glassGroup<Content: View>(
        @ViewBuilder content: () -> Content
    ) -> some View {

        content()
            .padding(5)
            .frame(maxWidth: .infinity, alignment: .trailing)
            .background(Color.clear)
    }

    // MARK: - Section Title

    private func sectionTitle(_ title: String) -> some View {

        Text(.localized(title))
            .font(.system(size: 15, weight: .semibold))
            .frame(maxWidth: .infinity, alignment: .trailing)
    }
}

// MARK: - Native Liquid Glass

private struct SignZIconGlass: ViewModifier {

    @Environment(\.colorScheme)
    private var colorScheme

    func body(content: Content) -> some View {

        Group {

            if #available(iOS 26.0, *) {

                content
                    .glassEffect(
                        .regular.interactive(),
                        in: .rect(cornerRadius: 15)
                    )

            } else {

                content
                    .background {
                        RoundedRectangle(
                            cornerRadius: 15,
                            style: .continuous
                        )
                        .fill(.ultraThinMaterial)
                    }
            }
        }
        .overlay {

            RoundedRectangle(
                cornerRadius: 15,
                style: .continuous
            )
            .strokeBorder(
                Color.primary.opacity(
                    colorScheme == .dark ? 0.16 : 0.10
                ),
                lineWidth: 0.6
            )
            .allowsHitTesting(false)
        }
    }
}

// MARK: - Transparent Background

private struct SignZTransparentSettingsBackground: ViewModifier {

    @ViewBuilder
    func body(content: Content) -> some View {

        if #available(iOS 16.0, *) {
            content
                .scrollContentBackground(.hidden)
        } else {
            content
        }
    }
}
