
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

    @Environment(\.colorScheme)
    private var colorScheme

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

                // MARK: - About

                _feedback()

                // MARK: - Appearance

                Section {
                    NavigationLink(
                        destination: AppearanceView()
                    ) {
                        _settingsLabel(
                            "Giao Diện",
                            icon: "paintbrush"
                        )
                    }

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
                }

                // MARK: - Device

                Section {
                    NavigationLink(
                        destination: DeviceUDIDView()
                    ) {
                        _settingsLabel(
                            "UDID Thiết Bị",
                            icon: "iphone.gen3"
                        )
                    }
                }

                // MARK: - Certificates

                NBSection(.localized("Chứng Chỉ")) {

                    if let cert = selectedCertificate {
                        CertificatesCellView(cert: cert)
                            .font(.system(size: 11))
                            .padding(.vertical, 0)
                    } else {
                        Text(.localized("Chưa Có Chứng Chỉ"))
                            .font(.system(size: 11))
                            .foregroundStyle(.secondary)
                            .padding(.vertical, 0)
                    }

                    NavigationLink(
                        destination: CertificatesView()
                    ) {
                        _settingsLabel(
                            "Chứng Chỉ",
                            icon: "checkmark.seal"
                        )
                    }

                } footer: {
                    _footer(
                        "Thêm và quản lý chứng chỉ dùng để ký ứng dụng."
                    )
                }

                // MARK: - Features

                NBSection(.localized("Tính Năng")) {

                    NavigationLink(
                        destination: ConfigurationView()
                    ) {
                        _settingsLabel(
                            "Tùy Chọn Ký",
                            icon: "signature"
                        )
                    }

                    NavigationLink(
                        destination: ArchiveView()
                    ) {
                        _settingsLabel(
                            "Lưu Trữ & Nén",
                            icon: "archivebox"
                        )
                    }

                    NavigationLink(
                        destination: InstallationView()
                    ) {
                        _settingsLabel(
                            "Cài Đặt Ứng Dụng",
                            icon: "arrow.down.circle"
                        )
                    }

                } footer: {
                    _footer(
                        "Cấu hình cách cài đặt ứng dụng, mức nén file ZIP và các chỉnh sửa tùy chỉnh cho ứng dụng."
                    )
                }

                // MARK: - Reset

                Section {
                    NavigationLink(
                        destination: ResetView()
                    ) {
                        _settingsLabel(
                            "Đặt Lại",
                            icon: "trash"
                        )
                    }

                } footer: {
                    _footer(
                        "Đặt lại nguồn, chứng chỉ, ứng dụng và dữ liệu chung của ứng dụng."
                    )
                }
            }

            // MARK: - Form Style

            .font(.system(size: 12))
            .listStyle(.insetGrouped)
            .modifier(
                SignZDropletTransparentScrollBackground()
            )
            .environment(
                \.defaultMinListRowHeight,
                29
            )
            .modifier(
                SignZDropletCompactSectionSpacing()
            )
            .listRowInsets(
                EdgeInsets(
                    top: 2,
                    leading: 8,
                    bottom: 2,
                    trailing: 8
                )
            )
            .listRowBackground(
                SignZDropletGlassRow()
            )
            .listRowSeparator(.hidden)
            .scrollIndicators(.hidden)
            .background(
                SignZDropletGlassBackdrop()
            )
            .tint(.accentColor)
            .frame(
                maxWidth: .infinity,
                maxHeight: .infinity
            )
        }
        .background(
            SignZDropletGlassBackdrop()
        )
    }

    // MARK: - Settings Label

    @ViewBuilder
    private func _settingsLabel(
        _ title: String,
        icon: String
    ) -> some View {

        Label {
            Text(.localized(title))
                .font(
                    .system(
                        size: 11.5,
                        weight: .medium
                    )
                )
                .lineLimit(1)
                .minimumScaleFactor(0.78)

        } icon: {

            Image(systemName: icon)
                .font(
                    .system(
                        size: 13,
                        weight: .medium
                    )
                )
                .symbolRenderingMode(.hierarchical)
                .frame(width: 19)
                .foregroundStyle(Color.accentColor)
        }
        .frame(
            minHeight: 29,
            alignment: .leading
        )
        .contentShape(Rectangle())
    }

    // MARK: - Footer

    @ViewBuilder
    private func _footer(
        _ title: String
    ) -> some View {

        Text(.localized(title))
            .font(.system(size: 9.5))
            .fixedSize(
                horizontal: false,
                vertical: true
            )
            .foregroundStyle(.secondary)
            .padding(.top, 1)
    }

    // MARK: - About SignZ

    @ViewBuilder
    private func _feedback() -> some View {

        Section {
            NavigationLink(
                destination: AboutView()
            ) {

                Label {

                    Text("Giới Thiệu SignZ")
                        .font(
                            .system(
                                size: 11.5,
                                weight: .medium
                            )
                        )
                        .lineLimit(1)
                        .minimumScaleFactor(0.78)

                } icon: {

                    FRAppIconView(size: 15)
                        .frame(
                            width: 19,
                            height: 19
                        )
                }
                .frame(
                    minHeight: 29,
                    alignment: .leading
                )
                .contentShape(Rectangle())
            }
        }
    }
}

// MARK: - Compact Section Spacing

private struct SignZDropletCompactSectionSpacing:
    ViewModifier {

    func body(content: Content) -> some View {

        if #available(iOS 17.0, *) {
            content.listSectionSpacing(4)
        } else {
            content
        }
    }
}

// MARK: - Transparent Form Background

private struct SignZDropletTransparentScrollBackground:
    ViewModifier {

    func body(content: Content) -> some View {

        if #available(iOS 16.0, *) {
            content.scrollContentBackground(.hidden)
        } else {
            content
        }
    }
}

// MARK: - Water Drop Liquid Glass

private struct SignZDropletGlassRow: View {

    @Environment(\.colorScheme)
    private var colorScheme

    private let shape = RoundedRectangle(
        cornerRadius: 17,
        style: .continuous
    )

    var body: some View {

        Group {

            if #available(iOS 26.0, *) {

                shape
                    .fill(.clear)
                    .glassEffect(
                        .regular,
                        in: shape
                    )

            } else {

                shape
                    .fill(.ultraThinMaterial)
            }
        }

        // Glass reflection
        .overlay {

            shape
                .fill(

                    LinearGradient(
                        stops: [

                            .init(
                                color: .white.opacity(
                                    colorScheme == .dark
                                        ? 0.13
                                        : 0.24
                                ),
                                location: 0
                            ),

                            .init(
                                color: .white.opacity(0.035),
                                location: 0.25
                            ),

                            .init(
                                color: .clear,
                                location: 0.65
                            ),

                            .init(
                                color: .white.opacity(
                                    colorScheme == .dark
                                        ? 0.07
                                        : 0.12
                                ),
                                location: 1
                            )
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .allowsHitTesting(false)
        }

        // Water drop glass border
        .overlay {

            shape
                .strokeBorder(

                    LinearGradient(
                        colors: colorScheme == .dark
                            ? [
                                .white.opacity(0.58),
                                .white.opacity(0.12),
                                .white.opacity(0.32),
                                .white.opacity(0.48)
                            ]
                            : [
                                .white.opacity(0.90),
                                .white.opacity(0.28),
                                .white.opacity(0.58)
                            ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),

                    lineWidth: colorScheme == .dark
                        ? 0.9
                        : 0.65
                )
                .allowsHitTesting(false)
        }

        // Inner water highlight
        .overlay(alignment: .topLeading) {

            Capsule()
                .fill(
                    Color.white.opacity(
                        colorScheme == .dark
                            ? 0.20
                            : 0.28
                    )
                )
                .frame(
                    width: 65,
                    height: 1
                )
                .padding(.leading, 20)
                .padding(.top, 1)
                .blur(radius: 1)
                .allowsHitTesting(false)
        }

        // Depth and shadow
        .shadow(
            color: .black.opacity(
                colorScheme == .dark
                    ? 0.23
                    : 0.045
            ),
            radius: colorScheme == .dark ? 11 : 6,
            x: 0,
            y: colorScheme == .dark ? 5 : 3
        )

        .padding(.vertical, 1)
    }
}

// MARK: - Liquid Glass Background

private struct SignZDropletGlassBackdrop: View {

    @Environment(\.colorScheme)
    private var colorScheme

    var body: some View {

        ZStack {

            Color(uiColor: .systemGroupedBackground)

            if colorScheme == .dark {

                LinearGradient(
                    colors: [
                        Color.white.opacity(0.065),
                        Color.clear,
                        Color.blue.opacity(0.035),
                        Color.clear
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )

                RadialGradient(
                    colors: [
                        Color.white.opacity(0.105),
                        Color.clear
                    ],
                    center: .topLeading,
                    startRadius: 5,
                    endRadius: 420
                )

            } else {

                LinearGradient(
                    colors: [
                        Color.accentColor.opacity(0.055),
                        Color.clear,
                        Color.white.opacity(0.20)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )

                RadialGradient(
                    colors: [
                        Color.white.opacity(0.42),
                        Color.clear
                    ],
                    center: .topLeading,
                    startRadius: 4,
                    endRadius: 360
                )
            }
        }
        .ignoresSafeArea()
    }
}
