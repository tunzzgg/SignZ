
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

                    VStack(alignment: .trailing, spacing: 25) {

                        // MARK: - Title

                        Text("Cài Đặt")
                            .font(.system(size: 27, weight: .bold))
                            .foregroundStyle(.primary)
                            .frame(maxWidth: .infinity, alignment: .trailing)

                        // MARK: - Main settings icons

                        HStack(spacing: 9) {
                            Spacer(minLength: 0)

                            NavigationLink(
                                destination: AboutView()
                            ) {
                                FRAppIconView(size: 25)
                                    .frame(width: 52, height: 52)
                                    .dropletGlass(radius: 18)
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel("Giới Thiệu SignZ")

                            NavigationLink(
                                destination: AppearanceView()
                            ) {
                                settingsIcon(
                                    "paintbrush.pointed",
                                    size: 21
                                )
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel("Giao Diện")

                            NavigationLink(
                                destination: AppIconView(
                                    currentIcon: $_currentIcon
                                )
                            ) {
                                settingsIcon(
                                    "app.badge",
                                    size: 21
                                )
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel("Icon Ứng Dụng")

                            NavigationLink(
                                destination: DeviceUDIDView()
                            ) {
                                settingsIcon(
                                    "iphone.gen3",
                                    size: 21
                                )
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel("UDID Thiết Bị")
                        }
                        .frame(maxWidth: .infinity, alignment: .trailing)

                        // MARK: - Certificates

                        VStack(alignment: .trailing, spacing: 10) {

                            Text("Chứng Chỉ")
                                .font(.system(size: 16, weight: .bold))
                                .foregroundStyle(.primary)

                            HStack(spacing: 5) {

                                if let cert = selectedCertificate {

                                    CertificatesCellView(cert: cert)
                                        .frame(maxWidth: .infinity)

                                } else {

                                    Text("Chưa Có Chứng Chỉ")
                                        .font(.system(size: 11))
                                        .foregroundStyle(.secondary)
                                        .frame(maxWidth: .infinity)
                                }

                                NavigationLink(
                                    destination: CertificatesView()
                                ) {
                                    Image(systemName: "checkmark.seal")
                                        .font(.system(size: 19, weight: .medium))
                                        .foregroundStyle(blue)
                                        .frame(width: 43, height: 43)
                                        .dropletGlass(radius: 15)
                                }
                                .buttonStyle(.plain)
                                .accessibilityLabel("Quản Lý Chứng Chỉ")
                            }
                            .padding(.horizontal, 7)
                            .padding(.vertical, 5)
                            .dropletGlass(radius: 19)
                        }

                        // MARK: - Features

                        VStack(alignment: .trailing, spacing: 11) {

                            Text("Tính Năng")
                                .font(.system(size: 16, weight: .bold))
                                .foregroundStyle(.primary)

                            HStack(spacing: 9) {

                                Spacer(minLength: 0)

                                NavigationLink(
                                    destination: ConfigurationView()
                                ) {
                                    settingsIcon("signature", size: 21)
                                }
                                .buttonStyle(.plain)
                                .accessibilityLabel("Tùy Chọn Ký")

                                NavigationLink(
                                    destination: ArchiveView()
                                ) {
                                    settingsIcon("archivebox", size: 21)
                                }
                                .buttonStyle(.plain)
                                .accessibilityLabel("Lưu Trữ Và Nén")

                                NavigationLink(
                                    destination: InstallationView()
                                ) {
                                    settingsIcon(
                                        "arrow.down.circle",
                                        size: 21
                                    )
                                }
                                .buttonStyle(.plain)
                                .accessibilityLabel("Cài Đặt Ứng Dụng")

                                NavigationLink(
                                    destination: ResetView()
                                ) {
                                    settingsIcon(
                                        "trash",
                                        size: 21,
                                        color: .red
                                    )
                                }
                                .buttonStyle(.plain)
                                .accessibilityLabel("Đặt Lại")
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .trailing)

                    }
                    .padding(.horizontal, 12)
                    .padding(.top, 18)
                    .padding(.bottom, 35)
                    .frame(
                        maxWidth: min(geometry.size.width, 370),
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

    // MARK: - Glass Icon

    @ViewBuilder
    private func settingsIcon(
        _ name: String,
        size: CGFloat,
        color: Color? = nil
    ) -> some View {

        Image(systemName: name)
            .font(.system(size: size, weight: .medium))
            .symbolRenderingMode(.hierarchical)
            .foregroundStyle(color ?? blue)
            .frame(width: 52, height: 52)
            .dropletGlass(radius: 18)
    }
}

// MARK: - Droplet Liquid Glass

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
                    color: .black.opacity(0.07),
                    radius: 5,
                    x: 0,
                    y: 3
                )
        }
    }
}

private extension View {

    func dropletGlass(radius: CGFloat = 18) -> some View {
        modifier(
            SignZDropletGlassModifier(radius: radius)
        )
    }
}
