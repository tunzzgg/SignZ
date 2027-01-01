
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

    private let blue = Color(
        red: 0.12,
        green: 0.39,
        blue: 0.92
    )

    private var selectedCertificate: CertificatePair? {
        guard _certificates.indices.contains(_storedSelectedCert) else {
            return nil
        }
        return _certificates[_storedSelectedCert]
    }

    var body: some View {
        NBNavigationView("") {
            GeometryReader { geometry in
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .trailing, spacing: 20) {

                        Text("Cài Đặt")
                            .font(.system(size: 27, weight: .bold))
                            .foregroundStyle(.primary)
                            .frame(maxWidth: .infinity, alignment: .trailing)

                        // Chứng chỉ dạng dọc
                        VStack(spacing: 8) {
                            Text("Chứng Chỉ")
                                .font(.system(size: 16, weight: .bold))

                            if let cert = selectedCertificate {
                                CertificatesCellView(
                                    cert: cert,
                                    layout: .vertical
                                )
                                .frame(width: 112)
                            } else {
                                Image(systemName: "checkmark.seal")
                                    .font(.system(size: 25))
                                    .foregroundStyle(blue)
                                    .frame(width: 65, height: 65)
                            }

                            NavigationLink(
                                destination: CertificatesView()
                            ) {
                                Image(systemName: "plus")
                                    .font(.system(size: 17, weight: .semibold))
                                    .foregroundStyle(blue)
                                    .frame(width: 42, height: 42)
                                    .signZGlass(radius: 15)
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel("Quản lý chứng chỉ")
                        }
                        .frame(maxWidth: .infinity, alignment: .trailing)

                    }
                    .padding(.top, 22)
                    .padding(.horizontal, 14)
                    .padding(.trailing, 75)
                    .frame(minHeight: geometry.size.height, alignment: .topTrailing)
                }
                .overlay(alignment: .trailing) {
                    settingsRail
                        .padding(.trailing, 76)
                        .padding(.vertical, 12)
                }
            }
            .background(Color.clear)
        }
        .background(Color.clear)
    }

    // MARK: - Vertical Settings Rail

    private var settingsRail: some View {
        VStack(spacing: 12) {

            NavigationLink(destination: AboutView()) {
                FRAppIconView(size: 24)
                    .frame(width: 48, height: 48)
                    .signZGlass(radius: 16)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Giới Thiệu SignZ")

            NavigationLink(destination: AppearanceView()) {
                railIcon("paintbrush.pointed")
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Giao Diện")

            NavigationLink(
                destination: AppIconView(currentIcon: $_currentIcon)
            ) {
                railIcon("app.badge")
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Icon Ứng Dụng")

            NavigationLink(destination: DeviceUDIDView()) {
                railIcon("iphone.gen3")
            }
            .buttonStyle(.plain)
            .accessibilityLabel("UDID Thiết Bị")

            Rectangle()
                .fill(Color.primary.opacity(0.12))
                .frame(width: 30, height: 1)
                .padding(.vertical, 3)

            NavigationLink(destination: ConfigurationView()) {
                railIcon("signature")
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Tùy Chọn Ký")

            NavigationLink(destination: ArchiveView()) {
                railIcon("archivebox")
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Lưu Trữ Và Nén")

            NavigationLink(destination: InstallationView()) {
                railIcon("arrow.down.circle")
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Cài Đặt Ứng Dụng")

            NavigationLink(destination: ResetView()) {
                railIcon("trash", color: .red)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Đặt Lại")
        }
        .padding(.vertical, 12)
        .padding(.horizontal, 6)
        .signZGlass(radius: 30)
        .fixedSize(horizontal: true, vertical: true)
    }

    private func railIcon(
        _ name: String,
        color: Color? = nil
    ) -> some View {
        Image(systemName: name)
            .font(.system(size: 20, weight: .medium))
            .symbolRenderingMode(.hierarchical)
            .foregroundStyle(color ?? blue)
            .frame(width: 48, height: 43)
            .contentShape(Rectangle())
    }
}

// MARK: - Liquid Glass

private struct SignZGlassModifier: ViewModifier {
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
                .background(.ultraThinMaterial)
                .clipShape(
                    RoundedRectangle(
                        cornerRadius: radius,
                        style: .continuous
                    )
                )
                .overlay {
                    RoundedRectangle(
                        cornerRadius: radius,
                        style: .continuous
                    )
                    .stroke(
                        Color.primary.opacity(0.13),
                        lineWidth: 0.7
                    )
                }
                .shadow(
                    color: .black.opacity(0.045),
                    radius: 7,
                    x: 0,
                    y: 3
                )
        }
    }
}

private extension View {
    func signZGlass(radius: CGFloat = 18) -> some View {
        modifier(SignZGlassModifier(radius: radius))
    }
}
