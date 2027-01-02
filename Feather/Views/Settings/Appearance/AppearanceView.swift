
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

    // MARK: - Appearance

    private var preferredScheme: ColorScheme? {
        switch _userIntefacerStyle {
        case UIUserInterfaceStyle.light.rawValue:
            return .light

        case UIUserInterfaceStyle.dark.rawValue:
            return .dark

        default:
            return nil
        }
    }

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

    // MARK: - Body

    var body: some View {

        ZStack(alignment: .topLeading) {

            Color(uiColor: .systemBackground)
                .ignoresSafeArea()

            SignZSettingsPageLayout {

                VStack(alignment: .leading, spacing: 12) {

                    // Heading

                    SignZSettingsHeading(
                        title: "Giao diện"
                    )

                    // MARK: Appearance Mode

                    SignZSettingsCard {

                        HStack {

                            SignZSettingsAction(
                                title: "Chế độ giao diện",
                                icon: currentModeIcon
                            ) {
                                changeAppearanceMode()
                            }

                            Spacer(minLength: 4)

                            infoButton(
                                "Chế độ giao diện",
                                "Chuyển đổi giữa giao diện sáng, tối và mặc định theo hệ thống."
                            )
                        }

                        SignZSettingsDivider()

                        AppearanceTintColorView()

                        SignZSettingsDivider()

                        HStack {

                            ColorPicker(
                                "Màu chủ đề",
                                selection: tintColorBinding,
                                supportsOpacity: false
                            )
                            .font(
                                .system(
                                    size: 12,
                                    weight: .semibold
                                )
                            )

                            Spacer(minLength: 4)

                            infoButton(
                                "Màu chủ đề",
                                "Tùy chỉnh màu sắc chủ đạo của SignZ."
                            )
                        }
                    }

                    // MARK: App Icons

                    SignZSettingsCard {

                        SignZCompactSettingsToggle(
                            title: "Biểu tượng thích ứng",
                            icon: "app.badge",
                            isOn: $_shouldChangeIconsBasedOffStyle,
                            tint: blue
                        )

                        if #available(iOS 18.2, *) {

                            SignZSettingsDivider()

                            SignZCompactSettingsToggle(
                                title: "Biểu tượng màu",
                                icon: "paintpalette",
                                isOn: $_shouldTintIcons,
                                tint: blue
                            )
                        }
                    }

                    // MARK: Library Appearance

                    SignZSettingsCard {

                        SignZSettingsMenu(
                            title: "Nguồn",
                            icon: "square.stack.3d.up",
                            selection: $_storeCellAppearance,
                            values: Array(storeMethods.indices),
                            label: {
                                storeMethods[$0].name
                            }
                        )

                        SignZSettingsNote(
                            text: storeMethods[
                                min(
                                    max(_storeCellAppearance, 0),
                                    storeMethods.count - 1
                                )
                            ].desc
                        )
                    }
                }

                // Dịch toàn bộ cụm giao diện xuống 80pt

                .padding(.top, 220)

                .frame(
                    maxWidth: .infinity,
                    alignment: .leading
                )
            }
        }

        .preferredColorScheme(preferredScheme)

        // MARK: Information Alert

        .alert(
            infoTitle,
            isPresented: $showInfo
        ) {

            Button("Đóng", role: .cancel) { }

        } message: {

            Text(infoMessage)
        }

        // MARK: Initial Appearance

        .onAppear {

            applyAppearanceMode(_userIntefacerStyle)

            UIApplication.topViewController()?
                .view.window?
                .tintColor = UIColor(
                    Color(hex: _selectedColorHex)
                )
        }

        // MARK: Appearance Changed

        .onChange(of: _userIntefacerStyle) { value in

            applyAppearanceMode(value)
        }

        // MARK: Theme Color Changed

        .onChange(of: _selectedColorHex) { value in

            UIApplication.topViewController()?
                .view.window?
                .tintColor = UIColor(
                    Color(hex: value)
                )
        }
    }

    // MARK: - Appearance Mode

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

        guard let style = UIUserInterfaceStyle(
            rawValue: value
        ) else {
            return
        }

        UIApplication.topViewController()?
            .view.window?
            .overrideUserInterfaceStyle = style
    }

    // MARK: - Information Button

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
                    .system(
                        size: 17,
                        weight: .semibold
                    )
                )
                .foregroundStyle(blue)
                .frame(
                    width: 27,
                    height: 30
                )
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Thông tin: \(title)")
    }
}

// MARK: - Compact Settings Toggle

private struct SignZCompactSettingsToggle: View {

    let title: String
    let icon: String

    @Binding var isOn: Bool

    let tint: Color

    var body: some View {

        HStack(spacing: 10) {

            Image(systemName: icon)
                .font(
                    .system(
                        size: 16,
                        weight: .semibold
                    )
                )
                .foregroundStyle(tint)
                .frame(
                    width: 20,
                    height: 24
                )

            Text(title)
                .font(
                    .system(
                        size: 12,
                        weight: .semibold
                    )
                )
                .foregroundStyle(
                    Color.primary
                )
                .fixedSize(
                    horizontal: false,
                    vertical: true
                )

            Spacer(minLength: 6)

            Toggle(
                title,
                isOn: $isOn
            )
            .labelsHidden()
            .tint(tint)
            .scaleEffect(
                0.82,
                anchor: .trailing
            )
            .frame(
                width: 43,
                height: 32,
                alignment: .trailing
            )
        }
        .frame(minHeight: 48)
        .contentShape(Rectangle())
    }
}
