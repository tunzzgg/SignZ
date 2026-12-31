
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

    private let blue = Color(
        red: 0.12,
        green: 0.39,
        blue: 0.92
    )

    var body: some View {

        NBNavigationView("") {

            GeometryReader { geometry in

                ScrollView(showsIndicators: false) {

                    VStack(
                        alignment: .trailing,
                        spacing: 17
                    ) {

                        // MARK: - Title

                        Text("Cài Đặt")
                            .font(
                                .system(
                                    size: 27,
                                    weight: .bold
                                )
                            )
                            .foregroundStyle(.primary)
                            .frame(
                                maxWidth: .infinity,
                                alignment: .trailing
                            )

                        // MARK: - Main Icons

                        HStack(spacing: 8) {

                            NavigationLink(
                                destination: AboutView()
                            ) {
                                FRAppIconView(size: 23)
                                    .frame(
                                        width: 48,
                                        height: 48
                                    )
                                    .dropletGlass(radius: 16)
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel("Giới Thiệu SignZ")

                            NavigationLink(
                                destination: AppearanceView()
                            ) {
                                settingsIcon(
                                    "paintbrush.pointed"
                                )
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel("Giao Diện")

                            NavigationLink(
                                destination: AppIconView(
                                    currentIcon: $_currentIcon
                                )
                            ) {
                                settingsIcon("app.badge")
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel("Icon Ứng Dụng")

                            NavigationLink(
                                destination: DeviceUDIDView()
                            ) {
                                settingsIcon("iphone.gen3")
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel("UDID Thiết Bị")
                        }
                        .frame(
                            maxWidth: .infinity,
                            alignment: .trailing
                        )

                        // MARK: - Certificates

                        VStack(
                            alignment: .trailing,
                            spacing: 7
                        ) {

                            Text("Chứng Chỉ")
                                .font(
                                    .system(
                                        size: 16,
                                        weight: .bold
                                    )
                                )
                                .foregroundStyle(.primary)

                            HStack(spacing: 7) {

                                if let cert = selectedCertificate {

                                    CertificatesCellView(cert: cert)
                                        .frame(maxWidth: .infinity)

                                } else {

                                    Text("Chưa Có Chứng Chỉ")
                                        .font(
                                            .system(
                                                size: 12,
                                                weight: .medium
                                            )
                                        )
                                        .foregroundStyle(.secondary)
                                        .frame(
                                            maxWidth: .infinity,
                                            alignment: .leading
                                        )
                                }

                                NavigationLink(
                                    destination: CertificatesView()
                                ) {

                                    Image(
                                        systemName: "checkmark.seal"
                                    )
                                    .font(
                                        .system(
                                            size: 21,
                                            weight: .medium
                                        )
                                    )
                                    .foregroundStyle(blue)
                                    .frame(
                                        width: 48,
                                        height: 48
                                    )
                                    .dropletGlass(radius: 16)
                                }
                                .buttonStyle(.plain)
                                .accessibilityLabel("Quản Lý Chứng Chỉ")
                            }
                            .padding(5)
                            .dropletGlass(radius: 20)
                        }

                        // MARK: - Features

                        VStack(
                            alignment: .trailing,
                            spacing: 7
                        ) {

                            Text("Tính Năng")
                                .font(
                                    .system(
                                        size: 16,
                                        weight: .bold
                                    )
                                )
                                .foregroundStyle(.primary)

                            HStack(spacing: 8) {

                                NavigationLink(
                                    destination: ConfigurationView()
                                ) {
                                    settingsIcon("signature")
                                }
                                .buttonStyle(.plain)
                                .accessibilityLabel("Tùy Chọn Ký")

                                NavigationLink(
                                    destination: ArchiveView()
                                ) {
                                    settingsIcon("archivebox")
                                }
                                .buttonStyle(.plain)
                                .accessibilityLabel("Lưu Trữ Và Nén")

                                NavigationLink(
                                    destination: InstallationView()
                                ) {
                                    settingsIcon("arrow.down.circle")
                                }
                                .buttonStyle(.plain)
                                .accessibilityLabel("Cài Đặt Ứng Dụng")

                                NavigationLink(
                                    destination: ResetView()
                                ) {
                                    settingsIcon(
                                        "trash",
                                        color: .red
                                    )
                                }
                                .buttonStyle(.plain)
                                .accessibilityLabel("Đặt Lại")
                            }
                        }

                    }
                    .padding(.top, 12)
                    .padding(.bottom, 25)
                    .frame(
                        width: min(
                            max(geometry.size.width - 28, 0),
                            370
                        ),
                        alignment: .trailing
                    )
                    .frame(
                        maxWidth: .infinity,
                        alignment: .trailing
                    )
                }
                .background(Color.clear)
            }
            .background(Color.clear)
        }
        .background(Color.clear)
    }

    // MARK: - Compact Glass Icon

    @ViewBuilder
    private func settingsIcon(
        _ name: String,
        color: Color? = nil
    ) -> some View {

        Image(systemName: name)
            .font(
                .system(
                    size: 20,
                    weight: .medium
                )
            )
            .symbolRenderingMode(.hierarchical)
            .foregroundStyle(color ?? blue)
            .frame(
                width: 48,
                height: 48
            )
            .dropletGlass(radius: 16)
            .contentShape(
                RoundedRectangle(
                    cornerRadius: 16,
                    style: .continuous
                )
            )
    }
}

// MARK: - Liquid Glass

private struct SignZDropletGlassModifier: ViewModifier {

    var radius: CGFloat

    func body(content: Content) -> some View {

        if #available(iOS 26.0, *) {

            content
                .glassEffect(
                    .regular,
                    in: RoundedRectangle(
                        cornerRadius: radius,
                        style: .continuous
                    )
                )

        } else {

            content
                .background {

                    RoundedRectangle(
                        cornerRadius: radius,
                        style: .continuous
                    )
                    .fill(.ultraThinMaterial)
                }
                .overlay {

                    RoundedRectangle(
                        cornerRadius: radius,
                        style: .continuous
                    )
                    .strokeBorder(
                        Color.primary.opacity(0.13),
                        lineWidth: 0.7
                    )
                }
                .shadow(
                    color: .black.opacity(0.06),
                    radius: 5,
                    x: 0,
                    y: 3
                )
        }
    }
}

private extension View {

    func dropletGlass(
        radius: CGFloat = 16
    ) -> some View {

        modifier(
            SignZDropletGlassModifier(
                radius: radius
            )
        )
    }
}
