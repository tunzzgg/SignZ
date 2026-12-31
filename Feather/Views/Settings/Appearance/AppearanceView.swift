
//
//  AppearanceView.swift
//  SignZ
//

import SwiftUI
import NimbleViews
import UIKit

struct AppearanceView: View {

    @AppStorage("Feather.userInterfaceStyle")
    private var _userIntefacerStyle: Int =
        UIUserInterfaceStyle.unspecified.rawValue

    @AppStorage("Feather.shouldTintIcons")
    private var _shouldTintIcons = false

    @AppStorage("Feather.shouldChangeIconsBasedOffStyle")
    private var _shouldChangeIconsBasedOffStyle = false

    @AppStorage("Feather.storeCellAppearance")
    private var _storeCellAppearance = 0

    @AppStorage("Feather.userTintColor")
    private var _selectedColorHex = "#1F63EB"

    private let blue = Color(
        red: 0.12,
        green: 0.39,
        blue: 0.92
    )

    private let storeMethods: [(name: String, desc: String)] = [
        (
            "Tiêu chuẩn",
            "Giao diện mặc định cho ứng dụng, chỉ bao gồm phụ đề."
        ),
        (
            "Mô tả chi tiết",
            "Thêm mô tả bản địa hóa của ứng dụng."
        )
    ]

    private var currentModeIcon: String {
        switch _userIntefacerStyle {
        case UIUserInterfaceStyle.light.rawValue:
            return "sun.max.fill"

        case UIUserInterfaceStyle.dark.rawValue:
            return "moon.stars.fill"

        default:
            return "circle.lefthalf.filled"
        }
    }

    private var currentModeName: String {
        switch _userIntefacerStyle {
        case UIUserInterfaceStyle.light.rawValue:
            return "Chế độ sáng"

        case UIUserInterfaceStyle.dark.rawValue:
            return "Chế độ tối"

        default:
            return "Mặc định"
        }
    }

    private var tintColorBinding: Binding<Color> {
        Binding(
            get: {
                Color(hex: _selectedColorHex)
            },
            set: {
                _selectedColorHex = $0.toHex()
            }
        )
    }

    private func changeAppearanceMode() {

        let nextMode: Int

        switch _userIntefacerStyle {
        case UIUserInterfaceStyle.unspecified.rawValue:
            nextMode = UIUserInterfaceStyle.light.rawValue

        case UIUserInterfaceStyle.light.rawValue:
            nextMode = UIUserInterfaceStyle.dark.rawValue

        default:
            nextMode = UIUserInterfaceStyle.unspecified.rawValue
        }

        withAnimation(
            .spring(response: 0.35, dampingFraction: 0.72)
        ) {
            _userIntefacerStyle = nextMode
        }

        applyAppearanceMode(nextMode)
    }

    private func applyAppearanceMode(_ value: Int) {

        guard let style = UIUserInterfaceStyle(rawValue: value)
        else {
            return
        }

        UIApplication.topViewController()?
            .view.window?
            .overrideUserInterfaceStyle = style
    }

    var body: some View {

        NBNavigationView("") {

            GeometryReader { geometry in

                ScrollView(showsIndicators: false) {

                    VStack(
                        alignment: .trailing,
                        spacing: 15
                    ) {

                        // Appearance Mode

                        HStack(spacing: 7) {

                            Spacer(minLength: 0)

                            Button {
                                changeAppearanceMode()
                            } label: {

                                Image(systemName: currentModeIcon)
                                    .font(.system(size: 19, weight: .semibold))
                                    .foregroundStyle(blue)
                                    .frame(width: 40, height: 40)
                                    .dropletGlass(radius: 14)
                            }
                            .buttonStyle(.plain)

                            SignZInfoButton(
                                title: "Chế độ giao diện",
                                message: "Chuyển đổi giữa giao diện sáng, tối và chế độ mặc định của hệ thống. Hiện tại: \(currentModeName)."
                            )
                        }

                        // Theme List

                        AppearanceTintColorView()
                            .frame(
                                width: min(
                                    geometry.size.width - 30,
                                    280
                                ),
                                alignment: .trailing
                            )

                        // Custom Color

                        HStack(spacing: 8) {

                            Spacer(minLength: 0)

                            ColorPicker(
                                "",
                                selection: tintColorBinding,
                                supportsOpacity: false
                            )
                            .labelsHidden()
                            .scaleEffect(0.82)
                            .frame(width: 35, height: 35)

                            SignZInfoButton(
                                title: "Màu chủ đề",
                                message: "Chọn màu chủ đề tùy chỉnh cho giao diện SignZ."
                            )
                        }
                        .padding(.horizontal, 8)
                        .padding(.vertical, 5)
                        .dropletGlass(radius: 15)

                        // Library

                        HStack(spacing: 12) {

                            Spacer(minLength: 0)

                            compactIconToggle(
                                icon: "app.badge",
                                title: "Biểu tượng thích ứng",
                                message: "Tự động thay đổi biểu tượng ứng dụng dựa trên chế độ giao diện.",
                                value: $_shouldChangeIconsBasedOffStyle
                            )

                            if #available(iOS 18.2, *) {

                                compactIconToggle(
                                    icon: "paintpalette",
                                    title: "Biểu tượng màu",
                                    message: "Sử dụng màu chủ đề cho các biểu tượng trong thư viện.",
                                    value: $_shouldTintIcons
                                )
                            }
                        }
                        .padding(.horizontal, 9)
                        .padding(.vertical, 8)
                        .dropletGlass(radius: 17)

                        // Sources

                        HStack(spacing: 8) {

                            Spacer(minLength: 0)

                            Menu {

                                ForEach(
                                    0..<storeMethods.count,
                                    id: \.self
                                ) { index in

                                    Button {
                                        _storeCellAppearance = index
                                    } label: {

                                        if _storeCellAppearance == index {

                                            Label(
                                                storeMethods[index].name,
                                                systemImage: "checkmark"
                                            )

                                        } else {

                                            Text(storeMethods[index].name)
                                        }
                                    }
                                }

                            } label: {

                                Image(systemName: "square.stack.3d.up")
                                    .font(.system(size: 17, weight: .semibold))
                                    .foregroundStyle(blue)
                                    .frame(width: 37, height: 37)
                                    .contentShape(Rectangle())
                            }

                            SignZInfoButton(
                                title: "Kiểu hiển thị nguồn",
                                message: "Tiêu chuẩn chỉ hiển thị phụ đề. Mô tả chi tiết bổ sung phần mô tả bản địa hóa của ứng dụng. Hiện tại: \(storeMethods[min(max(_storeCellAppearance, 0), storeMethods.count - 1)].name)."
                            )
                        }
                        .padding(.horizontal, 9)
                        .padding(.vertical, 7)
                        .dropletGlass(radius: 15)
                    }
                    .padding(.horizontal, 12)
                    .padding(.top, 110)
                    .padding(.bottom, 30)
                    .frame(
                        maxWidth: 320,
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
        .onChange(of: _userIntefacerStyle) { value in
            applyAppearanceMode(value)
        }
    }

    // MARK: - Compact Toggle

    private func compactIconToggle(
        icon: String,
        title: String,
        message: String,
        value: Binding<Bool>
    ) -> some View {

        HStack(spacing: 5) {

            Image(systemName: icon)
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(blue)
                .frame(width: 24, height: 30)

            SignZInfoButton(
                title: title,
                message: message
            )

            Toggle("", isOn: value)
                .labelsHidden()
                .scaleEffect(0.72)
                .frame(width: 39)
        }
        .fixedSize(horizontal: true, vertical: false)
    }
}

// MARK: - Information Button

struct SignZInfoButton: View {

    let title: String
    let message: String

    @State private var showInfo = false

    private let blue = Color(
        red: 0.12,
        green: 0.39,
        blue: 0.92
    )

    var body: some View {

        Button {
            showInfo = true
        } label: {

            Image(systemName: "exclamationmark.circle")
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(blue)
                .frame(width: 25, height: 30)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Thông tin: \(title)")
        .alert(title, isPresented: $showInfo) {

            Button("Đóng", role: .cancel) {}

        } message: {

            Text(message)
        }
    }
}

// MARK: - Liquid Glass

private struct SignZAppearanceGlass: ViewModifier {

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
        }
    }
}

private extension View {

    func dropletGlass(radius: CGFloat = 18) -> some View {

        modifier(
            SignZAppearanceGlass(radius: radius)
        )
    }
}
