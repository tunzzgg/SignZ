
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

    @State private var showInfo = false
    @State private var infoTitle = ""
    @State private var infoMessage = ""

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

    var body: some View {

        NBNavigationView("") {

            GeometryReader { geometry in

                ScrollView(showsIndicators: false) {

                    VStack(
                        alignment: .trailing,
                        spacing: 10
                    ) {

                        // MARK: Title

                        Text("Giao Diện")
                            .font(
                                .system(
                                    size: 27,
                                    weight: .bold
                                )
                            )
                            .foregroundStyle(.primary)
                            .padding(.bottom, 5)

                        // MARK: Appearance Mode

                        HStack(spacing: 7) {

                            Button {
                                changeAppearanceMode()
                            } label: {

                                Image(systemName: currentModeIcon)
                                    .font(
                                        .system(
                                            size: 20,
                                            weight: .semibold
                                        )
                                    )
                                    .foregroundStyle(blue)
                                    .frame(width: 42, height: 42)
                                    .dropletGlass(radius: 14)
                            }
                            .buttonStyle(.plain)

                            infoButton(
                                "Chế độ giao diện",
                                "Chuyển đổi giữa giao diện sáng, tối và mặc định theo hệ thống."
                            )
                        }

                        // MARK: Themes
                        // Không ép rộng và không bọc thêm lớp kính.

                        AppearanceTintColorView()

                        // MARK: Custom Color

                        HStack(spacing: 7) {

                            ColorPicker(
                                "",
                                selection: tintColorBinding,
                                supportsOpacity: false
                            )
                            .labelsHidden()
                            .scaleEffect(0.78)
                            .frame(width: 39, height: 39)

                            infoButton(
                                "Màu chủ đề",
                                "Tùy chỉnh màu sắc chủ đạo của SignZ."
                            )
                        }
                        .padding(.horizontal, 7)
                        .padding(.vertical, 2)
                        .dropletGlass(radius: 15)

                        // MARK: Library

                        VStack(spacing: 2) {

                            libraryRow(
                                icon: "app.badge",
                                title: "Biểu tượng thích ứng",
                                message: "Cho phép biểu tượng ứng dụng thích ứng với giao diện hiện tại.",
                                value: $_shouldChangeIconsBasedOffStyle
                            )

                            glassDivider()

                            if #available(iOS 18.2, *) {

                                libraryRow(
                                    icon: "paintpalette",
                                    title: "Biểu tượng màu",
                                    message: "Sử dụng biểu tượng ứng dụng có màu sắc.",
                                    value: $_shouldTintIcons
                                )
                            }
                        }
                        .fixedSize(horizontal: true, vertical: false)
                        .padding(.horizontal, 7)
                        .padding(.vertical, 5)
                        .dropletGlass(radius: 17)

                        // MARK: Sources

                        HStack(spacing: 7) {

                            Menu {

                                ForEach(
                                    storeMethods.indices,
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

                                            Text(
                                                storeMethods[index].name
                                            )
                                        }
                                    }
                                }

                            } label: {

                                Image(systemName: "square.stack.3d.up")
                                    .font(
                                        .system(
                                            size: 19,
                                            weight: .semibold
                                        )
                                    )
                                    .foregroundStyle(blue)
                                    .frame(width: 40, height: 40)
                            }

                            infoButton(
                                "Nguồn",
                                storeMethods[
                                    min(
                                        max(_storeCellAppearance, 0),
                                        storeMethods.count - 1
                                    )
                                ].desc
                            )
                        }
                        .padding(.horizontal, 7)
                        .padding(.vertical, 2)
                        .dropletGlass(radius: 15)
                    }
                    .frame(
                        width: min(
                            max(geometry.size.width - 28, 0),
                            290
                        ),
                        alignment: .trailing
                    )
                    .frame(
                        maxWidth: .infinity,
                        alignment: .trailing
                    )
                    .padding(.trailing, 12)
                    .padding(.top, 15)
                    .padding(.bottom, 25)
                }
                .background(Color.clear)
            }
            .background(Color.clear)
        }
        .background(Color.clear)
        .alert(infoTitle, isPresented: $showInfo) {

            Button("Đóng", role: .cancel) { }

        } message: {

            Text(infoMessage)
        }
        .onChange(of: _userIntefacerStyle) { value in
            applyAppearanceMode(value)
        }
        .onChange(of: _selectedColorHex) { value in

            UIApplication.topViewController()?
                .view.window?
                .tintColor = UIColor(Color(hex: value))
        }
    }

    // MARK: Appearance Mode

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
            .spring(
                response: 0.32,
                dampingFraction: 0.76
            )
        ) {
            _userIntefacerStyle = nextMode
        }

        applyAppearanceMode(nextMode)
    }

    private func applyAppearanceMode(_ value: Int) {

        guard let style = UIUserInterfaceStyle(rawValue: value) else {
            return
        }

        UIApplication.topViewController()?
            .view.window?
            .overrideUserInterfaceStyle = style
    }

    // MARK: Library Row

    private func libraryRow(
        icon: String,
        title: String,
        message: String,
        value: Binding<Bool>
    ) -> some View {

        HStack(spacing: 7) {

            Image(systemName: icon)
                .font(
                    .system(size: 16, weight: .semibold)
                )
                .foregroundStyle(blue)
                .frame(width: 27)

            infoButton(title, message)

            Toggle("", isOn: value)
                .labelsHidden()
                .tint(blue)
                .scaleEffect(0.78)
                .frame(width: 51, height: 34)
        }
        .fixedSize(horizontal: true, vertical: false)
        .frame(height: 40)
    }

    // MARK: Information Button

    private func infoButton(
        _ title: String,
        _ message: String
    ) -> some View {

        Button {

            infoTitle = title
            infoMessage = message
            showInfo = true

        } label: {

            Image(systemName: "exclamationmark.circle")
                .font(
                    .system(size: 17, weight: .semibold)
                )
                .foregroundStyle(blue)
                .frame(width: 27, height: 30)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Thông tin: \(title)")
    }

    // MARK: Divider

    private func glassDivider() -> some View {

        Rectangle()
            .fill(Color.primary.opacity(0.09))
            .frame(height: 0.5)
            .padding(.horizontal, 5)
    }
}

// MARK: Liquid Glass

private struct SignZAppearanceGlass: ViewModifier {

    var radius: CGFloat

    func body(content: Content) -> some View {

        if #available(iOS 26.0, *) {

            content.glassEffect(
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
                        lineWidth: 0.65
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
