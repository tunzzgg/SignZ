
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

    private var selectedCertificate: CertificatePair? {
        guard _storedSelectedCert >= 0,
              _storedSelectedCert < _certificates.count else {
            return nil
        }

        return _certificates[_storedSelectedCert]
    }

    var body: some View {
        NBNavigationView(.localized("Cài Đặt")) {

            Form {

                // MARK: Giới thiệu

                Section {
                    NavigationLink(destination: AboutView()) {
                        _settingsLabel(
                            "Giới Thiệu SignZ",
                            icon: nil,
                            appIcon: true
                        )
                    }
                    .modifier(SignZCompactGlassRow())
                }

                // MARK: Giao diện

                Section {
                    NavigationLink(destination: AppearanceView()) {
                        _settingsLabel(
                            "Giao Diện",
                            icon: "paintbrush"
                        )
                    }
                    .modifier(SignZCompactGlassRow())

                    NavigationLink(
                        destination: AppIconView(
                            currentIcon: $_currentIcon
                        )
                    ) {
                        _settingsLabel(
                            "Biểu Tượng Ứng Dụng",
                            icon: "app.badge"
                        )
                    }
                    .modifier(SignZCompactGlassRow())
                }

                // MARK: Thiết bị

                Section {
                    NavigationLink(destination: DeviceUDIDView()) {
                        _settingsLabel(
                            "UDID Thiết Bị",
                            icon: "iphone.gen3"
                        )
                    }
                    .modifier(SignZCompactGlassRow())
                }

                // MARK: Chứng chỉ

                NBSection(.localized("Chứng Chỉ")) {

                    if let cert = selectedCertificate {
                        CertificatesCellView(cert: cert)
                            .font(.system(size: 11))
                            .padding(.vertical, 0)
                            .modifier(SignZCompactGlassRow())
                    } else {
                        Text(.localized("Chưa Có Chứng Chỉ"))
                            .font(.system(size: 10))
                            .foregroundStyle(.secondary)
                            .frame(
                                maxWidth: .infinity,
                                alignment: .leading
                            )
                            .padding(.horizontal, 12)
                            .frame(height: 36)
                            .modifier(SignZCompactGlassRow())
                    }

                    NavigationLink(destination: CertificatesView()) {
                        _settingsLabel(
                            "Chứng Chỉ",
                            icon: "checkmark.seal"
                        )
                    }
                    .modifier(SignZCompactGlassRow())

                } footer: {
                    _footer(
                        "Thêm và quản lý chứng chỉ dùng để ký ứng dụng."
                    )
                }

                // MARK: Tính năng

                NBSection(.localized("Tính Năng")) {

                    NavigationLink(destination: ConfigurationView()) {
                        _settingsLabel(
                            "Tùy Chọn Ký",
                            icon: "signature"
                        )
                    }
                    .modifier(SignZCompactGlassRow())

                    NavigationLink(destination: ArchiveView()) {
                        _settingsLabel(
                            "Lưu Trữ & Nén",
                            icon: "archivebox"
                        )
                    }
                    .modifier(SignZCompactGlassRow())

                    NavigationLink(destination: InstallationView()) {
                        _settingsLabel(
                            "Cài Đặt Ứng Dụng",
                            icon: "arrow.down.circle"
                        )
                    }
                    .modifier(SignZCompactGlassRow())

                } footer: {
                    _footer(
                        "Cấu hình cách cài đặt ứng dụng, mức nén ZIP và các chỉnh sửa tùy chỉnh cho ứng dụng."
                    )
                }

                // MARK: Đặt lại

                Section {
                    NavigationLink(destination: ResetView()) {
                        _settingsLabel(
                            "Đặt Lại",
                            icon: "trash"
                        )
                    }
                    .modifier(SignZCompactGlassRow())

                } footer: {
                    _footer(
                        "Đặt lại nguồn, chứng chỉ, ứng dụng và dữ liệu chung của ứng dụng."
                    )
                }
            }

            .font(.system(size: 11))

            .listStyle(.insetGrouped)

            .modifier(SignZCompactTransparentList())

            .environment(
                \.defaultMinListRowHeight,
                30
            )

            .modifier(SignZCompactSectionSpacing())

            .listRowInsets(
                EdgeInsets(
                    top: 2,
                    leading: 7,
                    bottom: 2,
                    trailing: 7
                )
            )

            .listRowBackground(Color.clear)

            .listRowSeparator(.hidden)

            .scrollIndicators(.hidden)

            .background(SignZNeutralBackdrop())

            .tint(.accentColor)
        }
        .background(SignZNeutralBackdrop())
    }

    // MARK: - Settings Label

    @ViewBuilder
    private func _settingsLabel(
        _ title: String,
        icon: String?,
        appIcon: Bool = false
    ) -> some View {

        HStack(spacing: 10) {

            if appIcon {
                FRAppIconView(size: 17)
                    .frame(width: 20, height: 20)

            } else if let icon {

                Image(systemName: icon)
                    .font(.system(size: 13, weight: .medium))
                    .symbolRenderingMode(.hierarchical)
                    .foregroundStyle(Color.accentColor)
                    .frame(width: 20)
            }

            Text(.localized(title))
                .font(.system(size: 11, weight: .medium))
                .lineLimit(1)
                .minimumScaleFactor(0.75)

            Spacer(minLength: 2)
        }
        .frame(
            maxWidth: .infinity,
            minHeight: 30,
            alignment: .leading
        )
        .contentShape(Rectangle())
    }

    // MARK: - Footer

    @ViewBuilder
    private func _footer(_ title: String) -> some View {

        Text(.localized(title))
            .font(.system(size: 9))
            .foregroundStyle(.secondary)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.top, 1)
    }
}

// MARK: - Compact Section Spacing

private struct SignZCompactSectionSpacing: ViewModifier {

    @ViewBuilder
    func body(content: Content) -> some View {

        if #available(iOS 17.0, *) {
            content.listSectionSpacing(4)
        } else {
            content
        }
    }
}

// MARK: - Transparent List

private struct SignZCompactTransparentList: ViewModifier {

    @ViewBuilder
    func body(content: Content) -> some View {

        if #available(iOS 16.0, *) {
            content.scrollContentBackground(.hidden)
        } else {
            content
        }
    }
}

// MARK: - Individual Liquid Glass Rows

private struct SignZCompactGlassRow: ViewModifier {

    @Environment(\.colorScheme)
    private var colorScheme

    func body(content: Content) -> some View {

        content
            .padding(.horizontal, 10)
            .padding(.vertical, 2)
            .background {
                RoundedRectangle(
                    cornerRadius: 15,
                    style: .continuous
                )
                .fill(
                    colorScheme == .dark
                    ? Color.white.opacity(0.035)
                    : Color.white.opacity(0.08)
                )
            }
            .modifier(SignZNativeGlassEffect())
            .overlay {
                RoundedRectangle(
                    cornerRadius: 15,
                    style: .continuous
                )
                .strokeBorder(
                    LinearGradient(
                        colors: [
                            Color.white.opacity(
                                colorScheme == .dark ? 0.38 : 0.75
                            ),
                            Color.white.opacity(
                                colorScheme == .dark ? 0.10 : 0.30
                            ),
                            Color.white.opacity(
                                colorScheme == .dark ? 0.24 : 0.48
                            )
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 0.8
                )
            }
            .shadow(
                color: colorScheme == .dark
                ? .black.opacity(0.20)
                : .black.opacity(0.045),
                radius: 5,
                x: 0,
                y: 2
            )
            .padding(.vertical, 1)
    }
}

// MARK: - Native iOS Liquid Glass

private struct SignZNativeGlassEffect: ViewModifier {

    @ViewBuilder
    func body(content: Content) -> some View {

        if #available(iOS 26.0, *) {

            content
                .glassEffect(
                    .regular,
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
}

// MARK: - Neutral Background

private struct SignZNeutralBackdrop: View {

    @Environment(\.colorScheme)
    private var colorScheme

    var body: some View {

        Group {
            if colorScheme == .dark {
                Color(uiColor: .systemBackground)
            } else {
                Color(uiColor: .systemGroupedBackground)
            }
        }
        .ignoresSafeArea()
    }
}
