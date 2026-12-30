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
            Form {
                _feedback()

                Section {
                    NavigationLink(destination: AppearanceView()) {
                        _settingsLabel("Giao Diện", icon: "paintbrush")
                    }

                    NavigationLink(destination: AppIconView(currentIcon: $_currentIcon)) {
                        _settingsLabel("Biểu Tượng Ứng Dụng", icon: "app.badge")
                    }
                }

                Section {
                    NavigationLink(destination: DeviceUDIDView()) {
                        _settingsLabel("UDID Thiết Bị", icon: "iphone.gen3")
                    }
                }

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

                    NavigationLink(destination: CertificatesView()) {
                        _settingsLabel("Chứng Chỉ", icon: "checkmark.seal")
                    }
                } footer: {
                    _footer("Thêm và quản lý chứng chỉ dùng để ký ứng dụng.")
                }

                NBSection(.localized("Tính Năng")) {
                    NavigationLink(destination: ConfigurationView()) {
                        _settingsLabel("Tùy Chọn Ký", icon: "signature")
                    }

                    NavigationLink(destination: ArchiveView()) {
                        _settingsLabel("Lưu Trữ & Nén", icon: "archivebox")
                    }

                    NavigationLink(destination: InstallationView()) {
                        _settingsLabel("Cài Đặt Ứng Dụng", icon: "arrow.down.circle")
                    }
                } footer: {
                    _footer("Cấu hình cách cài đặt ứng dụng, mức nén file ZIP và các chỉnh sửa tùy chỉnh cho ứng dụng.")
                }

                Section {
                    NavigationLink(destination: ResetView()) {
                        _settingsLabel("Đặt Lại", icon: "trash")
                    }
                } footer: {
                    _footer("Đặt lại nguồn, chứng chỉ, ứng dụng và dữ liệu chung của ứng dụng.")
                }
            }
            .font(.system(size: 12))
            .listStyle(.insetGrouped)
            .modifier(SignZDropletTransparentScrollBackground())
            .environment(\.defaultMinListRowHeight, 31)
            .modifier(SignZDropletCompactSectionSpacing())
            .listRowInsets(EdgeInsets(top: 3, leading: 8, bottom: 3, trailing: 8))
            .listRowBackground(SignZDropletGlassRow())
            .listRowSeparator(.hidden)
            .scrollIndicators(.hidden)
            .background(SignZDropletGlassBackdrop())
            .tint(.accentColor)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .background(SignZDropletGlassBackdrop())
    }

    @ViewBuilder
    private func _settingsLabel(_ title: String, icon: String) -> some View {
        Label {
            Text(.localized(title))
                .font(.system(size: 12, weight: .medium))
                .lineLimit(1)
                .minimumScaleFactor(0.78)
        } icon: {
            Image(systemName: icon)
                .font(.system(size: 14, weight: .medium))
                .symbolRenderingMode(.hierarchical)
                .frame(width: 20)
                .foregroundStyle(Color.accentColor)
        }
        .frame(minHeight: 31, alignment: .leading)
        .contentShape(Rectangle())
    }

    @ViewBuilder
    private func _footer(_ title: String) -> some View {
        Text(.localized(title))
            .font(.system(size: 10))
            .fixedSize(horizontal: false, vertical: true)
            .foregroundStyle(.secondary)
            .padding(.top, 1)
    }

    @ViewBuilder
    private func _feedback() -> some View {
        Section {
            NavigationLink(destination: AboutView()) {
                Label {
                    Text("Giới Thiệu SignZ")
                        .font(.system(size: 12, weight: .medium))
                        .lineLimit(1)
                        .minimumScaleFactor(0.78)
                } icon: {
                    FRAppIconView(size: 15)
                        .frame(width: 20, height: 20)
                }
                .frame(minHeight: 31, alignment: .leading)
                .contentShape(Rectangle())
            }
        }
    }
}

// MARK: - Compact layout

private struct SignZDropletCompactSectionSpacing: ViewModifier {
    @ViewBuilder
    func body(content: Content) -> some View {
        if #available(iOS 17.0, *) {
            content.listSectionSpacing(5)
        } else {
            content
        }
    }
}

private struct SignZDropletTransparentScrollBackground: ViewModifier {
    @ViewBuilder
    func body(content: Content) -> some View {
        if #available(iOS 16.0, *) {
            content.scrollContentBackground(.hidden)
        } else {
            content
        }
    }
}

// MARK: - Water-drop Liquid Glass

/// Lớp kính trong suốt hiệu ứng giọt nước đặt phía sau từng hàng trong Form.
private struct SignZDropletGlassRow: View {
    var body: some View {
        RoundedRectangle(cornerRadius: 13, style: .continuous)
            .fill(.ultraThinMaterial)
            .overlay {
                RoundedRectangle(cornerRadius: 13, style: .continuous)
                    .fill(
                        LinearGradient(
                            stops: [
                                .init(color: .white.opacity(0.48), location: 0),
                                .init(color: .white.opacity(0.12), location: 0.28),
                                .init(color: .white.opacity(0.025), location: 0.72),
                                .init(color: .white.opacity(0.20), location: 1)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            }
            .overlay(alignment: .top) {
                RoundedRectangle(cornerRadius: 13, style: .continuous)
                    .stroke(
                        LinearGradient(
                            colors: [
                                .white.opacity(0.95),
                                .white.opacity(0.38),
                                .white.opacity(0.12)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1
                    )
            }
            .overlay {
                RoundedRectangle(cornerRadius: 13, style: .continuous)
                    .stroke(Color.white.opacity(0.22), lineWidth: 0.5)
            }
            .shadow(color: .white.opacity(0.55), radius: 5, x: -2, y: -2)
            .shadow(color: .black.opacity(0.055), radius: 7, x: 2, y: 4)
            .padding(.vertical, 1)
    }
}

private struct SignZDropletGlassBackdrop: View {
    var body: some View {
        ZStack {
            Color(uiColor: .systemGroupedBackground)

            LinearGradient(
                colors: [
                    Color.accentColor.opacity(0.055),
                    Color.clear,
                    Color.white.opacity(0.20)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            // Ánh sáng phản xạ nhẹ giúp vật liệu trong suốt trông giống mặt nước.
            RadialGradient(
                colors: [.white.opacity(0.42), .clear],
                center: .topLeading,
                startRadius: 4,
                endRadius: 360
            )
        }
        .ignoresSafeArea()
    }
}
