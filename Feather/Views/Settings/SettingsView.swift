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
    @AppStorage("feather.selectedCert") private var _storedSelectedCert: Int = 0
    @State private var _currentIcon: String? = UIApplication.shared.alternateIconName

    @FetchRequest(
        entity: CertificatePair.entity(),
        sortDescriptors: [NSSortDescriptor(keyPath: \CertificatePair.date, ascending: false)],
        animation: .snappy
    ) private var _certificates: FetchedResults<CertificatePair>

    private var selectedCertificate: CertificatePair? {
        guard _storedSelectedCert >= 0, _storedSelectedCert < _certificates.count else {
            return nil
        }
        return _certificates[_storedSelectedCert]
    }

    var body: some View {
        NBNavigationView(.localized("Cài Đặt")) {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 11) {
                    _navigationRow("Giới Thiệu SignZ", icon: nil) {
                        AboutView()
                    }

                    VStack(spacing: 7) {
                        _navigationRow("Giao Diện", icon: "paintbrush") {
                            AppearanceView()
                        }
                        _navigationRow("Biểu Tượng Ứng Dụng", icon: "app.badge") {
                            AppIconView(currentIcon: $_currentIcon)
                        }
                    }

                    _navigationRow("UDID Thiết Bị", icon: "iphone.gen3") {
                        DeviceUDIDView()
                    }

                    _sectionTitle("Chứng Chỉ")

                    VStack(spacing: 7) {
                        if let cert = selectedCertificate {
                            CertificatesCellView(cert: cert)
                                .font(.system(size: 11))
                                .padding(.horizontal, 12)
                                .padding(.vertical, 5)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(SignZClearDropletSurface())
                        } else {
                            Text(.localized("Chưa Có Chứng Chỉ"))
                                .font(.system(size: 11))
                                .foregroundStyle(.secondary)
                                .frame(maxWidth: .infinity, minHeight: 42, alignment: .leading)
                                .padding(.horizontal, 13)
                                .background(SignZClearDropletSurface())
                        }

                        _navigationRow("Chứng Chỉ", icon: "checkmark.seal") {
                            CertificatesView()
                        }
                    }

                    _sectionFooter("Thêm và quản lý chứng chỉ dùng để ký ứng dụng.")

                    _sectionTitle("Tính Năng")

                    VStack(spacing: 7) {
                        _navigationRow("Tùy Chọn Ký", icon: "signature") {
                            ConfigurationView()
                        }
                        _navigationRow("Lưu Trữ & Nén", icon: "archivebox") {
                            ArchiveView()
                        }
                        _navigationRow("Cài Đặt Ứng Dụng", icon: "arrow.down.circle") {
                            InstallationView()
                        }
                    }

                    _sectionFooter("Cấu hình cách cài đặt ứng dụng, mức nén file ZIP và các chỉnh sửa tùy chỉnh cho ứng dụng.")

                    _navigationRow("Đặt Lại", icon: "trash") {
                        ResetView()
                    }
                    .padding(.top, 2)

                    _sectionFooter("Đặt lại nguồn, chứng chỉ, ứng dụng và dữ liệu chung của ứng dụng.")
                }
                .padding(.horizontal, 10)
                .padding(.top, 8)
                .padding(.bottom, 18)
                .frame(maxWidth: 560)
                .frame(maxWidth: .infinity)
            }
            .background(SignZDropletSettingsBackdrop())
        }
        .background(SignZDropletSettingsBackdrop())
    }

    @ViewBuilder
    private func _navigationRow<Destination: View>(
        _ title: String,
        icon: String?,
        @ViewBuilder destination: () -> Destination
    ) -> some View {
        NavigationLink(destination: destination()) {
            HStack(spacing: 10) {
                ZStack {
                    if let icon {
                        Image(systemName: icon)
                            .font(.system(size: 14, weight: .medium))
                            .symbolRenderingMode(.hierarchical)
                            .foregroundStyle(Color.accentColor)
                    } else {
                        FRAppIconView(size: 17)
                    }
                }
                .frame(width: 22, height: 22)

                Text(.localized(title))
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(.primary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.78)

                Spacer(minLength: 4)

                Image(systemName: "chevron.right")
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundStyle(.tertiary)
            }
            .padding(.horizontal, 13)
            .frame(minHeight: 43)
            .contentShape(RoundedRectangle(cornerRadius: 15, style: .continuous))
            .background(SignZClearDropletSurface())
        }
        .buttonStyle(SignZDropletPressStyle())
    }

    private func _sectionTitle(_ title: String) -> some View {
        Text(.localized(title))
            .font(.system(size: 17, weight: .bold))
            .foregroundStyle(.primary)
            .padding(.leading, 13)
            .padding(.top, 5)
            .padding(.bottom, 1)
    }

    private func _sectionFooter(_ title: String) -> some View {
        Text(.localized(title))
            .font(.system(size: 10))
            .foregroundStyle(.secondary)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, 13)
            .padding(.top, -3)
    }
}

// MARK: - Transparent water-droplet glass

/// Uses Apple's native Liquid Glass on iOS 26+, with a visual fallback on older iOS.
private struct SignZClearDropletSurface: View {
    private let shape = RoundedRectangle(cornerRadius: 15, style: .continuous)

    var body: some View {
        Group {
            if #available(iOS 26.0, *) {
                shape
                    .fill(.clear)
                    .glassEffect(.regular.interactive(), in: shape)
                    .overlay {
                        shape
                            .strokeBorder(
                                LinearGradient(
                                    colors: [
                                        .white.opacity(0.78),
                                        .white.opacity(0.20),
                                        .white.opacity(0.08),
                                        .white.opacity(0.42)
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 0.8
                            )
                    }
                    .overlay(alignment: .topLeading) {
                        Ellipse()
                            .fill(
                                LinearGradient(
                                    colors: [.white.opacity(0.32), .white.opacity(0.02)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: 110, height: 24)
                            .blur(radius: 9)
                            .padding(.leading, 12)
                            .padding(.top, 2)
                            .clipShape(shape)
                    }
                    .shadow(color: .black.opacity(0.055), radius: 7, x: 0, y: 4)
            } else {
                shape
                    .fill(.ultraThinMaterial)
                    .overlay {
                        shape.strokeBorder(.white.opacity(0.48), lineWidth: 0.8)
                    }
            }
        }
    }
}


private struct SignZDropletSettingsBackdrop: View {
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(uiColor: .systemGroupedBackground),
                    Color.accentColor.opacity(0.075),
                    Color(uiColor: .secondarySystemGroupedBackground),
                    Color(uiColor: .systemGroupedBackground)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            RadialGradient(
                colors: [.white.opacity(0.38), .clear],
                center: .topLeading,
                startRadius: 2,
                endRadius: 330
            )
        }
        .ignoresSafeArea()
    }
}

private struct SignZDropletPressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.975 : 1)
            .brightness(configuration.isPressed ? 0.025 : 0)
            .animation(.spring(response: 0.28, dampingFraction: 0.68), value: configuration.isPressed)
    }
}
