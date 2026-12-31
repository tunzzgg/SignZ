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

    private let blue = Color(red: 0.12, green: 0.39, blue: 0.92)

    var body: some View {
        NBNavigationView("") {
            GeometryReader { geometry in
                HStack(alignment: .top, spacing: 7) {

                    // Ná»i dung chÃ­nh náº±m bÃªn trÃ¡i thanh icon Settings.
                    ScrollView(showsIndicators: false) {
                        VStack(alignment: .trailing, spacing: 18) {
                            Text("CÃ i Äáº·t")
                                .font(.system(size: 27, weight: .bold))
                                .foregroundStyle(.primary)
                                .frame(maxWidth: .infinity, alignment: .trailing)

                            certificateSection
                        }
                        .padding(.top, 12)
                        .padding(.bottom, 25)
                        .frame(maxWidth: .infinity, alignment: .trailing)
                    }

                    // Thanh icon dá»c Äáº·t sÃ¡t bÃªn trÃ¡i Tabbar.
                    settingsDock
                        .padding(.top, 62)
                        .padding(.trailing, 1)
                }
                .padding(.leading, 12)
                .padding(.trailing, 2)
                .frame(
                    width: geometry.size.width,
                    height: geometry.size.height,
                    alignment: .topTrailing
                )
                .background(Color.clear)
            }
            .background(Color.clear)
        }
        .background(Color.clear)
        .tint(blue)
    }

    // MARK: - Vertical Settings Dock

    private var settingsDock: some View {
        VStack(spacing: 5) {

            NavigationLink(destination: AboutView()) {
                if #available(iOS 26.0, *) {
                    FRAppIconView(size: 21)
                        .frame(width: 40, height: 40)
                        .contentShape(Circle())
                } else {
                    Image(systemName: "info.circle")
                        .font(.system(size: 19, weight: .medium))
                        .foregroundStyle(blue)
                        .frame(width: 40, height: 40)
                }
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Giá»i Thiá»u SignZ")

            NavigationLink(destination: AppearanceView()) {
                dockIcon("paintbrush.pointed")
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Giao Diá»n")

            NavigationLink(
                destination: AppIconView(currentIcon: $_currentIcon)
            ) {
                dockIcon("app.badge")
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Icon á»¨ng Dá»¥ng")

            NavigationLink(destination: DeviceUDIDView()) {
                dockIcon("iphone.gen3")
            }
            .buttonStyle(.plain)
            .accessibilityLabel("UDID Thiáº¿t Bá»")

            dockDivider

            NavigationLink(destination: ConfigurationView()) {
                dockIcon("signature")
            }
            .buttonStyle(.plain)
            .accessibilityLabel("TÃ¹y Chá»n KÃ½")

            NavigationLink(destination: ArchiveView()) {
                dockIcon("archivebox")
            }
            .buttonStyle(.plain)
            .accessibilityLabel("LÆ°u Trá»¯ VÃ  NÃ©n")

            NavigationLink(destination: InstallationView()) {
                dockIcon("arrow.down.circle")
            }
            .buttonStyle(.plain)
            .accessibilityLabel("CÃ i Äáº·t á»¨ng Dá»¥ng")

            NavigationLink(destination: ResetView()) {
                dockIcon("trash", color: .red)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Äáº·t Láº¡i")
        }
        .padding(.vertical, 7)
        .padding(.horizontal, 4)
        .signZSettingsGlass(
            shape: RoundedRectangle(
                cornerRadius: 27,
                style: .continuous
            )
        )
        .fixedSize(horizontal: true, vertical: true)
    }

    private var dockDivider: some View {
        Rectangle()
            .fill(Color.primary.opacity(0.10))
            .frame(width: 25, height: 1)
            .padding(.vertical, 3)
            .accessibilityHidden(true)
    }

    private func dockIcon(
        _ name: String,
        color: Color? = nil
    ) -> some View {
        Image(systemName: name)
            .font(.system(size: 18, weight: .medium))
            .symbolRenderingMode(.hierarchical)
            .foregroundStyle(color ?? blue)
            .frame(width: 40, height: 40)
            .contentShape(Circle())
    }

    // MARK: - Certificates

    private var certificateSection: some View {
        VStack(alignment: .trailing, spacing: 8) {
            Text("Chá»©ng Chá»")
                .font(.system(size: 16, weight: .bold))
                .foregroundStyle(.primary)

            HStack(spacing: 6) {
                if let cert = selectedCertificate {
                    CertificatesCellView(cert: cert)
                        .frame(maxWidth: .infinity)
                } else {
                    Text("ChÆ°a CÃ³ Chá»©ng Chá»")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }

                NavigationLink(destination: CertificatesView()) {
                    Image(systemName: "checkmark.seal")
                        .font(.system(size: 19, weight: .medium))
                        .foregroundStyle(blue)
                        .frame(width: 43, height: 43)
                        .contentShape(Circle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Quáº£n LÃ½ Chá»©ng Chá»")
            }
            .padding(5)
            .signZSettingsGlass(
                shape: RoundedRectangle(
                    cornerRadius: 21,
                    style: .continuous
                )
            )
        }
    }
}

// MARK: - Shared Liquid Glass Surface

private struct SignZSettingsGlassModifier<S: Shape>: ViewModifier {
    let shape: S

    func body(content: Content) -> some View {
        if #available(iOS 26.0, *) {
            content.glassEffect(.regular, in: shape)
        } else {
            content
                .background(.ultraThinMaterial, in: shape)
                .overlay {
                    shape.strokeBorder(
                        Color.primary.opacity(0.12),
                        lineWidth: 0.7
                    )
                }
                .shadow(
                    color: .black.opacity(0.055),
                    radius: 8,
                    x: 0,
                    y: 3
                )
        }
    }
}

private extension View {
    func signZSettingsGlass<S: Shape>(shape: S) -> some View {
        modifier(SignZSettingsGlassModifier(shape: shape))
    }
}
