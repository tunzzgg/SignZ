//
//  SettingsView.swift
//  SignZ
//
//  Settings workspace with an inline Liquid Glass navigation rail.
//

import SwiftUI
import UIKit
import NimbleViews

private enum SignZSettingsPage: String, CaseIterable, Identifiable {
    case about
    case appearance
    case appIcon
    case udid
    case certificates
    case signing
    case archive
    case installation
    case reset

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
        self == .reset ? .red : Color(red: 0.12, green: 0.39, blue: 0.92)
    }
}

struct SettingsView: View {
    @State private var isSettingsExpanded = false
    @State private var selectedPage: SignZSettingsPage?

    @State private var currentIcon: String? =
        UIApplication.shared.alternateIconName

    private let blue = Color(red: 0.12, green: 0.39, blue: 0.92)
    private let railWidth: CGFloat = 62

    var body: some View {
        GeometryReader { geometry in
            HStack(spacing: 8) {
                contentPanel
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .frame(
                        width: max(0, geometry.size.width - railWidth - 12),
                        height: geometry.size.height
                    )
                    .clipped()

                settingsDock
                    .frame(width: railWidth)
                    .frame(maxHeight: .infinity)
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
            .background(Color.clear)
        }
        .background(Color.clear)
        .tint(blue)
    }

    // MARK: - Main content panel

    @ViewBuilder
    private var contentPanel: some View {
        ZStack(alignment: .topLeading) {
            SignZSettingsGlassBackdrop()

            if let page = selectedPage {
                pageContent(for: page)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(Color.clear)
                    .transition(.asymmetric(
                        insertion: .move(edge: .leading).combined(with: .opacity),
                        removal: .opacity
                    ))
            } else {
                VStack(alignment: .leading, spacing: 7) {
                    Text("Cài Đặt")
                        .font(.system(size: 30, weight: .bold, design: .rounded))
                        .foregroundStyle(.primary)

                    Text("Quản Lý SignZ")
                        .font(.system(size: 15, weight: .medium))
                        .foregroundStyle(.secondary)

                    Spacer(minLength: 0)

                    if !isSettingsExpanded {
                        Text("Chọn biểu tượng cài đặt để mở nội dung.")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundStyle(.secondary)
                            .padding(.bottom, 22)
                    }
                }
                .padding(.leading, 20)
                .padding(.trailing, 12)
                .padding(.top, 34)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            }
        }
        .overlay(alignment: .topLeading) {
            if selectedPage != nil {
                Button {
                    withAnimation(.spring(response: 0.34, dampingFraction: 0.84)) {
                        selectedPage = nil
                    }
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 19, weight: .semibold))
                        .foregroundStyle(blue)
                        .frame(width: 43, height: 43)
                        .signZSettingsGlass(shape: Circle(), interactive: true)
                        .contentShape(Circle())
                }
                .buttonStyle(.plain)
                .padding(.leading, 12)
                .padding(.top, 5)
                .accessibilityLabel("Trở về cài đặt")
                .zIndex(20)
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .animation(.spring(response: 0.38, dampingFraction: 0.86), value: selectedPage)
    }

    @ViewBuilder
    private func pageContent(for page: SignZSettingsPage) -> some View {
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

    // MARK: - Right settings rail

    private var settingsDock: some View {
        VStack(spacing: 9) {
            Spacer(minLength: 0)

            if isSettingsExpanded {
                VStack(spacing: 8) {
                    ForEach(SignZSettingsPage.allCases) { page in
                        settingsPageButton(page)
                    }
                }
                .padding(6)
                .signZSettingsGlass(
                    shape: RoundedRectangle(cornerRadius: 28, style: .continuous)
                )
                .transition(
                    .move(edge: .trailing)
                        .combined(with: .opacity)
                        .combined(with: .scale(scale: 0.92, anchor: .trailing))
                )
            }

            Button {
                withAnimation(.spring(response: 0.34, dampingFraction: 0.82)) {
                    if isSettingsExpanded {
                        selectedPage = nil
                        isSettingsExpanded = false
                    } else {
                        isSettingsExpanded = true
                    }
                }
            } label: {
                Image(systemName: isSettingsExpanded ? "xmark" : "gearshape.2.fill")
                    .font(.system(size: 19, weight: .semibold))
                    .symbolRenderingMode(.hierarchical)
                    .foregroundStyle(blue)
                    .frame(width: 50, height: 50)
                    .signZSettingsGlass(shape: Circle(), interactive: true)
                    .contentShape(Circle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(isSettingsExpanded ? "Đóng cài đặt" : "Mở cài đặt")
        }
        .padding(.bottom, 26)
        .frame(width: railWidth)
        .background(Color.clear)
        .animation(.spring(response: 0.38, dampingFraction: 0.82), value: isSettingsExpanded)
    }

    private func settingsPageButton(_ page: SignZSettingsPage) -> some View {
        let isSelected = selectedPage == page

        return Button {
            withAnimation(.spring(response: 0.38, dampingFraction: 0.84)) {
                selectedPage = page
                isSettingsExpanded = true
            }
        } label: {
            Image(systemName: page.icon)
                .font(.system(size: 18, weight: .medium))
                .symbolRenderingMode(.hierarchical)
                .foregroundStyle(isSelected ? page.tint : blue)
                .frame(width: 43, height: 43)
                .background {
                    if isSelected {
                        Circle()
                            .fill(page.tint.opacity(0.13))
                            .padding(2)
                    }
                }
                .signZSettingsGlass(shape: Circle(), interactive: true)
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(page.title)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

// MARK: - Liquid Glass

private struct SignZSettingsGlassModifier<S: Shape>: ViewModifier {
    let shape: S
    var interactive = false

    func body(content: Content) -> some View {
        if #available(iOS 26.0, *) {
            content.glassEffect(
                interactive ? .regular.interactive() : .regular,
                in: shape
            )
        } else {
            content
                .background(.ultraThinMaterial, in: shape)
                .overlay {
                    shape.stroke(
                        LinearGradient(
                            colors: [
                                Color.white.opacity(0.72),
                                Color.primary.opacity(0.09),
                                Color.white.opacity(0.30)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 0.8
                    )
                }
                .shadow(color: .black.opacity(0.045), radius: 8, x: 0, y: 3)
        }
    }
}

private extension View {
    func signZSettingsGlass<S: Shape>(
        shape: S,
        interactive: Bool = false
    ) -> some View {
        modifier(SignZSettingsGlassModifier(shape: shape, interactive: interactive))
    }
}
