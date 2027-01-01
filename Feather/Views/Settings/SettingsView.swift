
//
//  SettingsView.swift
//  SignZ
//
//  Compact Liquid Glass Settings Workspace.
//

import SwiftUI
import UIKit
import NimbleViews

private enum SignZSettingsPage: String, CaseIterable, Identifiable {

    case about, appearance, appIcon, udid
    case certificates, signing, archive, installation, reset

    var id: String { rawValue }

    var title: String {
        switch self {
        case .about: return "Giới thiệu"
        case .appearance: return "Giao diện"
        case .appIcon: return "Icon ứng dụng"
        case .udid: return "UDID thiết bị"
        case .certificates: return "Chứng chỉ"
        case .signing: return "Tùy chọn ký"
        case .archive: return "Lưu trữ & Nén"
        case .installation: return "Trình cài đặt"
        case .reset: return "Đặt lại"
        }
    }

    var icon: String {
        switch self {
        case .about: return "info.circle"
        case .appearance: return "paintbrush.pointed"
        case .appIcon: return "app.badge"
        case .udid: return "iphone.gen3"
        case .certificates: return "checkmark.seal"
        case .signing: return "signature"
        case .archive: return "archivebox"
        case .installation: return "arrow.down.circle"
        case .reset: return "trash"
        }
    }

    var tint: Color {
        self == .reset
        ? .red
        : Color(red: 0.12, green: 0.39, blue: 0.92)
    }
}

struct SettingsView: View {

    @State private var isSettingsExpanded = false
    @State private var selectedPage: SignZSettingsPage?

    @State private var currentIcon: String? =
        UIApplication.shared.alternateIconName

    private let blue = Color(
        red: 0.12,
        green: 0.39,
        blue: 0.92
    )

    private let railWidth: CGFloat = 96
    private let buttonSize: CGFloat = 39

    var body: some View {

        GeometryReader { geometry in

            let isShowingPage = selectedPage != nil

            let compactPanelWidth = railWidth + 36

            let panelWidth = isShowingPage
            ? max(0, geometry.size.width - railWidth)
            : compactPanelWidth

            HStack(spacing: 0) {

                contentPanel
                    .frame(
                        width: panelWidth,
                        height: geometry.size.height
                    )
                    .clipped()

                settingsDock
                    .frame(
                        width: railWidth,
                        height: geometry.size.height
                    )
            }
            .frame(
                width: geometry.size.width,
                height: geometry.size.height,
                alignment: .trailing
            )
            .background(Color.clear)
        }
        .background(Color.clear)
        .tint(blue)
    }

    // MARK: - Content Panel

    @ViewBuilder
    private var contentPanel: some View {

        ZStack {

            // NỀN TRẮNG HOÀN TOÀN
            Color.white

            if let page = selectedPage {

                pageContent(for: page)
                    .padding(.top, 54)
                    .padding(.horizontal, 2)
                    .frame(
                        maxWidth: .infinity,
                        maxHeight: .infinity
                    )
                    .background(Color.white)
                    .environment(
                        \.defaultMinListRowHeight,
                        36
                    )
                    .environment(
                        \.defaultMinListHeaderHeight,
                        25
                    )
                    .font(.system(size: 14))
                    .scrollContentBackground(.hidden)
                    .listStyle(.insetGrouped)
                    .listRowSpacing(4)
                    .listRowBackground(
                        RoundedRectangle(
                            cornerRadius: 15,
                            style: .continuous
                        )
                        .fill(.ultraThinMaterial)
                        .overlay {
                            RoundedRectangle(
                                cornerRadius: 15,
                                style: .continuous
                            )
                            .stroke(
                                Color.white.opacity(0.65),
                                lineWidth: 0.7
                            )
                        }
                    )
                    .transition(
                        .asymmetric(
                            insertion: .move(edge: .leading)
                                .combined(with: .opacity),
                            removal: .opacity
                        )
                    )

            } else {

                VStack(spacing: 7) {

                    Spacer(minLength: 0)

                    Text("Cài Đặt")
                        .font(
                            .system(
                                size: 21,
                                weight: .bold,
                                design: .rounded
                            )
                        )
                        .foregroundStyle(.primary)
                        .multilineTextAlignment(.center)
                        .minimumScaleFactor(0.75)
                        .lineLimit(1)

                    Text("Quản Lý SignZ")
                        .font(
                            .system(
                                size: 10.5,
                                weight: .medium
                            )
                        )
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .minimumScaleFactor(0.72)
                        .lineLimit(1)

                    Spacer(minLength: 0)
                }
                .frame(
                    maxWidth: .infinity,
                    maxHeight: .infinity
                )
                .padding(.horizontal, 10)
                .transition(.opacity)
            }
        }
        .background(Color.white)
        .clipShape(
            RoundedRectangle(
                cornerRadius: 25,
                style: .continuous
            )
        )
        .overlay {
            RoundedRectangle(
                cornerRadius: 25,
                style: .continuous
            )
            .strokeBorder(
                Color.black.opacity(0.07),
                lineWidth: 0.8
            )
            .allowsHitTesting(false)
        }
        .animation(
            .spring(
                response: 0.36,
                dampingFraction: 0.86
            ),
            value: selectedPage
        )
    }

    // MARK: - Page Content

    @ViewBuilder
    private func pageContent(
        for page: SignZSettingsPage
    ) -> some View {

        switch page {

        case .about:
            AboutView()

        case .appearance:
            AppearanceView()

        case .appIcon:
            AppIconView(currentIcon: $currentIcon)

        case .udid:
            DeviceUDIDView()

        case .certificates:
            NBNavigationView(.localized("Certificates")) {
                CertificatesView()
            }

        case .signing:
            ConfigurationView()

        case .archive:
            ArchiveView()

        case .installation:
            InstallationView()

        case .reset:
            ResetView()
        }
    }

    // MARK: - Right Dock

    private var settingsDock: some View {

        VStack(spacing: 0) {

            Spacer(minLength: 0)

            VStack(spacing: 8) {

                // NÚT TRỞ VỀ RIÊNG BIỆT

                if selectedPage != nil {

                    Button {

                        withAnimation(
                            .spring(
                                response: 0.34,
                                dampingFraction: 0.84
                            )
                        ) {
                            selectedPage = nil
                        }

                    } label: {

                        Image(systemName: "chevron.left")
                            .font(
                                .system(
                                    size: 16,
                                    weight: .semibold
                                )
                            )
                            .foregroundStyle(blue)
                            .frame(
                                width: buttonSize,
                                height: buttonSize
                            )
                            .signZSettingsGlass(
                                shape: Circle(),
                                interactive: true
                            )
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Trở lại")
                }

                // CỘT CHỨC NĂNG

                if isSettingsExpanded {

                    VStack(spacing: 5) {

                        ForEach(
                            SignZSettingsPage.allCases
                        ) { page in

                            settingsPageButton(page)
                        }
                    }
                    .padding(4)
                    .signZSettingsGlass(
                        shape: RoundedRectangle(
                            cornerRadius: 23,
                            style: .continuous
                        )
                    )
                    .transition(
                        .move(edge: .bottom)
                            .combined(with: .opacity)
                            .combined(
                                with: .scale(
                                    scale: 0.93,
                                    anchor: .bottom
                                )
                            )
                    )
                }

                // HAI NÚT ĐƯỢC GỘP CHUNG MỘT NỀN KÍNH

                HStack(spacing: 5) {

                    // NÚT X

                    Button {

                        withAnimation(
                            .spring(
                                response: 0.34,
                                dampingFraction: 0.82
                            )
                        ) {

                            isSettingsExpanded = false
                        }

                    } label: {

                        Image(systemName: "xmark")
                            .font(
                                .system(
                                    size: 16,
                                    weight: .semibold
                                )
                            )
                            .foregroundStyle(blue)
                            .frame(
                                width: buttonSize,
                                height: buttonSize
                            )
                            .contentShape(Circle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Đóng cài đặt")

                    // NÚT BÁNH RĂNG

                    Button {

                        withAnimation(
                            .spring(
                                response: 0.36,
                                dampingFraction: 0.84
                            )
                        ) {

                            isSettingsExpanded.toggle()
                        }

                    } label: {

                        Image(systemName: "gearshape.2.fill")
                            .font(
                                .system(
                                    size: 16,
                                    weight: .semibold
                                )
                            )
                            .symbolRenderingMode(.hierarchical)
                            .foregroundStyle(blue)
                            .frame(
                                width: buttonSize,
                                height: buttonSize
                            )
                            .contentShape(Circle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Mở cài đặt")
                }
                .padding(4)

                // NỀN CHUNG BAO QUANH CẢ HAI NÚT
                .signZSettingsGlass(
                    shape: Capsule(),
                    interactive: true
                )
            }
            .frame(maxWidth: .infinity)
            .padding(.bottom, 28)
        }
        .frame(width: railWidth)
        .frame(maxHeight: .infinity)
        .background(Color.clear)
        .animation(
            .spring(
                response: 0.36,
                dampingFraction: 0.84
            ),
            value: isSettingsExpanded
        )
        .animation(
            .spring(
                response: 0.34,
                dampingFraction: 0.84
            ),
            value: selectedPage
        )
    }

    // MARK: - Function Buttons

    private func settingsPageButton(
        _ page: SignZSettingsPage
    ) -> some View {

        let isSelected = selectedPage == page

        return Button {

            withAnimation(
                .spring(
                    response: 0.36,
                    dampingFraction: 0.84
                )
            ) {

                selectedPage = page
                isSettingsExpanded = true
            }

        } label: {

            Image(systemName: page.icon)
                .font(
                    .system(
                        size: 17,
                        weight: .medium
                    )
                )
                .symbolRenderingMode(.hierarchical)
                .foregroundStyle(
                    isSelected ? page.tint : blue
                )
                .frame(
                    width: buttonSize,
                    height: buttonSize
                )
                .background {

                    if isSelected {

                        Circle()
                            .fill(
                                page.tint.opacity(0.12)
                            )
                            .padding(2)
                    }
                }
                .signZSettingsGlass(
                    shape: Circle(),
                    interactive: true
                )
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(page.title)
        .accessibilityAddTraits(
            isSelected ? .isSelected : []
        )
    }
}

// MARK: - Liquid Glass Modifier

private struct SignZSettingsGlassModifier<S: Shape>: ViewModifier {

    let shape: S
    var interactive = false

    func body(content: Content) -> some View {

        if #available(iOS 26.0, *) {

            content.glassEffect(
                interactive
                ? .regular.interactive()
                : .regular,
                in: shape
            )

        } else {

            content
                .background(
                    .ultraThinMaterial,
                    in: shape
                )
                .overlay {

                    shape.stroke(
                        LinearGradient(
                            colors: [
                                Color.white.opacity(0.85),
                                Color.primary.opacity(0.06),
                                Color.white.opacity(0.40)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 0.8
                    )
                }
                .shadow(
                    color: .black.opacity(0.035),
                    radius: 5,
                    x: 0,
                    y: 1
                )
        }
    }
}

// MARK: - Glass Extension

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
