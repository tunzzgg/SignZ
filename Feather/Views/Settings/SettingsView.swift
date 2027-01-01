
//
//  SettingsView.swift
//  SignZ
//

import SwiftUI
import UIKit
import NimbleViews

struct SettingsView: View {

    @State private var isSettingsExpanded = false

    @State private var currentIcon: String? =
        UIApplication.shared.alternateIconName

    private let blue = Color(
        red: 0.12,
        green: 0.39,
        blue: 0.92
    )

    var body: some View {

        NBNavigationView("") {

            GeometryReader { geometry in

                ZStack(alignment: .topTrailing) {

                    Color.clear
                        .ignoresSafeArea()

                    // MARK: - Header

                    VStack(alignment: .trailing, spacing: 12) {

                        Text("Cài Đặt")
                            .font(.system(size: 29, weight: .bold))
                            .foregroundStyle(.primary)

                        Text("Quản Lý SignZ")
                            .font(.system(size: 15, weight: .medium))
                            .foregroundStyle(.secondary)
                    }
                    .padding(.top, 22)
                    .padding(.horizontal, 18)
                    .padding(.trailing, 8)

                    // MARK: - Settings Dock

                    settingsDock
                        .frame(width: 58)
                        .padding(.trailing, 5)
                        .padding(.bottom, 28)
                        .frame(
                            maxWidth: .infinity,
                            maxHeight: .infinity,
                            alignment: .bottomTrailing
                        )
                        .zIndex(100)
                }
                .frame(
                    width: geometry.size.width,
                    height: geometry.size.height
                )
                .background(Color.clear)
            }
            .background(Color.clear)
        }
        .background(Color.clear)
        .tint(blue)
    }

    // MARK: - Settings Dock

    private var settingsDock: some View {

        VStack(spacing: 10) {

            // Expanded menu

            if isSettingsExpanded {

                VStack(spacing: 9) {

                    menuLink(
                        "info.circle",
                        title: "Giới Thiệu SignZ",
                        destination: AboutView()
                    )

                    menuLink(
                        "paintbrush.pointed",
                        title: "Giao Diện",
                        destination: AppearanceView()
                    )

                    menuLink(
                        "app.badge",
                        title: "Icon Ứng Dụng",
                        destination: AppIconView(
                            currentIcon: $currentIcon
                        )
                    )

                    menuLink(
                        "iphone.gen3",
                        title: "UDID Thiết Bị",
                        destination: DeviceUDIDView()
                    )

                    menuLink(
                        "checkmark.seal",
                        title: "Chứng Chỉ",
                        destination: CertificatesView()
                    )

                    menuLink(
                        "signature",
                        title: "Tùy Chọn Ký",
                        destination: ConfigurationView()
                    )

                    menuLink(
                        "archivebox",
                        title: "Lưu Trữ",
                        destination: ArchiveView()
                    )

                    menuLink(
                        "arrow.down.circle",
                        title: "Cài Đặt Ứng Dụng",
                        destination: InstallationView()
                    )

                    menuLink(
                        "trash",
                        title: "Đặt Lại",
                        destination: ResetView(),
                        color: .red
                    )
                }
                .padding(7)
                .signZSettingsGlass(
                    shape: RoundedRectangle(
                        cornerRadius: 29,
                        style: .continuous
                    )
                )
                .transition(
                    .asymmetric(
                        insertion:
                            .move(edge: .bottom)
                            .combined(with: .opacity)
                            .combined(
                                with: .scale(
                                    scale: 0.85,
                                    anchor: .bottom
                                )
                            ),
                        removal:
                            .scale(
                                scale: 0.75,
                                anchor: .bottom
                            )
                            .combined(with: .opacity)
                    )
                )
                .zIndex(1)
            }

            // MARK: - Separate Open / Close Buttons

            if isSettingsExpanded {

                // CLOSE BUTTON

                Button(action: closeSettings) {

                    Image(systemName: "xmark")
                        .font(
                            .system(
                                size: 20,
                                weight: .semibold
                            )
                        )
                        .foregroundStyle(blue)
                        .frame(width: 50, height: 50)
                        .signZSettingsGlass(
                            shape: Circle()
                        )
                        .contentShape(Circle())
                }
                .buttonStyle(.plain)
                .frame(width: 54, height: 54)
                .contentShape(Rectangle())
                .zIndex(10)
                .accessibilityLabel("Thu gọn cài đặt")

            } else {

                // OPEN BUTTON

                Button(action: openSettings) {

                    Image(systemName: "gearshape.2.fill")
                        .font(
                            .system(
                                size: 20,
                                weight: .semibold
                            )
                        )
                        .symbolRenderingMode(.hierarchical)
                        .foregroundStyle(blue)
                        .frame(width: 50, height: 50)
                        .signZSettingsGlass(
                            shape: Circle(),
                            interactive: true
                        )
                        .contentShape(Circle())
                }
                .buttonStyle(.plain)
                .frame(width: 54, height: 54)
                .contentShape(Rectangle())
                .zIndex(10)
                .accessibilityLabel("Mở cài đặt")
            }
        }
        .frame(width: 58)
        .animation(
            .spring(
                response: 0.38,
                dampingFraction: 0.80
            ),
            value: isSettingsExpanded
        )
    }

    // MARK: - Open Settings

    private func openSettings() {

        withAnimation(
            .spring(
                response: 0.38,
                dampingFraction: 0.80
            )
        ) {
            isSettingsExpanded = true
        }
    }

    // MARK: - Close Settings

    private func closeSettings() {

        withAnimation(
            .spring(
                response: 0.32,
                dampingFraction: 0.82
            )
        ) {
            isSettingsExpanded = false
        }
    }

    // MARK: - Menu Item

    private func menuLink<Destination: View>(
        _ icon: String,
        title: String,
        destination: Destination,
        color: Color? = nil
    ) -> some View {

        NavigationLink(destination: destination) {

            Image(systemName: icon)
                .font(
                    .system(
                        size: 18,
                        weight: .medium
                    )
                )
                .symbolRenderingMode(.hierarchical)
                .foregroundStyle(color ?? blue)
                .frame(width: 43, height: 43)
                .signZSettingsGlass(
                    shape: Circle()
                )
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(title)
    }
}

// MARK: - Settings Liquid Glass

private struct SignZSettingsGlassModifier<S: Shape>: ViewModifier {

    let shape: S
    var interactive = false

    func body(content: Content) -> some View {

        if #available(iOS 26.0, *) {

            if interactive {

                content.glassEffect(
                    .regular.interactive(),
                    in: shape
                )

            } else {

                content.glassEffect(
                    .regular,
                    in: shape
                )
            }

        } else {

            content
                .background(
                    .ultraThinMaterial,
                    in: shape
                )
                .overlay {

                    shape.stroke(
                        Color.primary.opacity(0.13),
                        lineWidth: 0.7
                    )
                }
                .shadow(
                    color: .black.opacity(0.055),
                    radius: 7,
                    x: 0,
                    y: 3
                )
        }
    }
}

// MARK: - View Extension

private extension View {

    func signZSettingsGlass<S: Shape>(
        shape: S,
        interactive: Bool = false
    ) -> some View {

        modifier(
            SignZSettingsGlassModifier(
                shape: shape,
                interactive: interactive
            )
        )
    }
}
