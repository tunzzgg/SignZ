
//
//  SettingsView.swift
//  SignZ
//
//  Compact Liquid Glass settings workspace.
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

    // Đủ rộng cho hai nút 39x39 phía dưới.
    private let railWidth: CGFloat = 88

    var body: some View {
        GeometryReader { geometry in

            let isShowingPage = selectedPage != nil

            // Khung tiêu đề khi chưa mở chức năng.
            let compactPanelWidth = railWidth + 36

            // Khi mở chức năng, khung nội dung mở rộng
            // đến sát khu vực Dock.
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

    // MARK: - Main Glass Panel

    @ViewBuilder
    private var contentPanel: some View {

        ZStack(alignment: .topLeading) {

            SignZSettingsGlassBackdrop()

            if let page = selectedPage {

                pageContent(for: page)
                    .padding(.top, 54)
                    .padding(.horizontal, 2)
                    .frame(
                        maxWidth: .infinity,
                        maxHeight: .infinity
                    )
                    .background(Color.clear)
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
                                Color.white.opacity(0.48),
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

                // Tiêu đề nằm chính giữa khung nội dung.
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
                .padding(.horizontal, 14)
            }
        }
        .background {
            RoundedRectangle(
                cornerRadius: 25,
                style: .continuous
            )
            .fill(Color.white.opacity(0.94))
            .background(
                .ultraThinMaterial,
                in: RoundedRectangle(
                    cornerRadius: 25,
                    style: .continuous
                )
            )
        }
        .overlay {
            RoundedRectangle(
                cornerRadius: 25,
                style: .continuous
            )
            .strokeBorder(
                LinearGradient(
                    colors: [
                        Color.white.opacity(0.76),
                        Color.white.opacity(0.20),
                        Color.primary.opacity(0.055)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ),
                lineWidth: 0.9
            )
            .allowsHitTesting(false)
        }
        .clipShape(
            RoundedRectangle(
                cornerRadius: 25,
                style: .continuous
            )
        )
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
                // Không thay thế nút bánh răng hoặc nút X.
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
                            .frame(width: 39, height: 39)
                            .signZSettingsGlass(
                                shape: Circle(),
                                interactive: true
                            )
                            .contentShape(Circle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Trở lại")
                }

                // CỘT NÚT CHỨC NĂNG
                // Mở rộng phía trên hai nút điều khiển.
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

                // NÚT X VÀ BÁNH RĂNG
                // Luôn nằm bên dưới cột chức năng.
                HStack(spacing: 7) {

                    // Nút đóng cột chức năng.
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
                            .frame(width: 39, height: 39)
                            .signZSettingsGlass(
                                shape: Circle(),
                                interactive: true
                            )
                            .contentShape(Circle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Đóng cài đặt")

                    // Nút bánh răng độc lập.
                    // Nhấn để mở hoặc thu gọn cột chức năng.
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
                            .frame(width: 39, height: 39)
                            .signZSettingsGlass(
                                shape: Circle(),
                                interactive: true
                            )
                            .contentShape(Circle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Mở cài đặt")
                }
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

    // MARK: - Individual Function Button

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
                .frame(width: 39, height: 39)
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
                                Color.white.opacity(0.78),
                                Color.primary.opacity(0.075),
                                Color.white.opacity(0.34)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 0.8
                    )
                }
                .shadow(
                    color: .black.opacity(0.04),
                    radius: 7,
                    x: 0,
                    y: 2
                )
        }
    }
}

// MARK: - Glass View Extension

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
