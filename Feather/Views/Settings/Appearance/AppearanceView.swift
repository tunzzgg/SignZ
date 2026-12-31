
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
    private var _shouldTintIcons: Bool = false

    @AppStorage("Feather.shouldChangeIconsBasedOffStyle")
    private var _shouldChangeIconsBasedOffStyle: Bool = false

    @AppStorage("Feather.storeCellAppearance")
    private var _storeCellAppearance: Int = 0

    @AppStorage("Feather.userTintColor")
    private var _selectedColorHex: String = "#1F63EB"

    private let blue = Color(
        red: 0.12,
        green: 0.39,
        blue: 0.92
    )

    private let storeMethods: [(name: String, desc: String)] = [
        (
            .localized("Standard"),
            .localized("Default style for the app, only includes subtitle.")
        ),
        (
            .localized("Big Description"),
            .localized("Adds the localized description of the app.")
        )
    ]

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

    // MARK: Appearance Mode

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
            return "Sáng"

        case UIUserInterfaceStyle.dark.rawValue:
            return "Tối"

        default:
            return "Mặc định"
        }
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

        withAnimation(.spring(response: 0.35, dampingFraction: 0.75)) {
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

    // MARK: Main View

    var body: some View {

        NBNavigationView("") {

            GeometryReader { geometry in

                ScrollView(showsIndicators: false) {

                    VStack(alignment: .trailing, spacing: 17) {

                        // Title

                        Text("Giao Diện")
                            .font(.system(size: 25, weight: .bold))
                            .foregroundStyle(.primary)
                            .frame(
                                maxWidth: .infinity,
                                alignment: .trailing
                            )

                        // Appearance Mode

                        HStack(spacing: 9) {

                            Spacer()

                            Text(currentModeName)
                                .font(.system(size: 11, weight: .medium))
                                .foregroundStyle(.secondary)

                            Button {
                                changeAppearanceMode()
                            } label: {

                                Image(systemName: currentModeIcon)
                                    .font(.system(size: 20, weight: .semibold))
                                    .symbolRenderingMode(.hierarchical)
                                    .foregroundStyle(blue)
                                    .frame(width: 44, height: 44)
                                    .dropletGlass(radius: 15)
                                    .modifier(
                                        SignZSymbolReplaceTransition()
                                    )
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel(
                                "Chuyển chế độ giao diện: \(currentModeName)"
                            )
                        }

                        // Theme

                        VStack(alignment: .trailing, spacing: 8) {

                            sectionTitle("Chủ Đề")

                            AppearanceTintColorView()
                                .frame(height: 230)
                                .padding(5)
                                .dropletGlass(radius: 19)
                        }

                        // Custom Color

                        HStack(spacing: 9) {

                            Spacer(minLength: 0)

                            Text("Màu Chủ Đề")
                                .font(.system(size: 12, weight: .medium))
                                .foregroundStyle(.primary)

                            ColorPicker(
                                "",
                                selection: tintColorBinding,
                                supportsOpacity: false
                            )
                            .labelsHidden()
                            .scaleEffect(0.78)
                            .frame(width: 37, height: 37)
                            .dropletGlass(radius: 13)
                        }
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .dropletGlass(radius: 17)

                        // Library

                        VStack(alignment: .trailing, spacing: 8) {

                            sectionTitle("Thư Viện")

                            VStack(spacing: 0) {

                                compactToggle(
                                    "Biểu Tượng Thích Ứng",
                                    icon: "app.badge",
                                    value: $_shouldChangeIconsBasedOffStyle
                                )

                                if #available(iOS 18.2, *) {

                                    glassDivider()

                                    compactToggle(
                                        "Biểu Tượng Màu",
                                        icon: "paintpalette",
                                        value: $_shouldTintIcons
                                    )
                                }
                            }
                            .padding(.horizontal, 10)
                            .padding(.vertical, 4)
                            .dropletGlass(radius: 18)
                        }

                        // Sources

                        VStack(alignment: .trailing, spacing: 8) {

                            sectionTitle("Nguồn")

                            VStack(alignment: .trailing, spacing: 0) {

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

                                    HStack(spacing: 8) {

                                        Spacer(minLength: 0)

                                        VStack(
                                            alignment: .trailing,
                                            spacing: 2
                                        ) {

                                            Text(
                                                storeMethods[
                                                    min(
                                                        max(_storeCellAppearance, 0),
                                                        storeMethods.count - 1
                                                    )
                                                ].name
                                            )
                                            .font(
                                                .system(
                                                    size: 12,
                                                    weight: .semibold
                                                )
                                            )
                                            .foregroundStyle(.primary)

                                            Text(
                                                storeMethods[
                                                    min(
                                                        max(_storeCellAppearance, 0),
                                                        storeMethods.count - 1
                                                    )
                                                ].desc
                                            )
                                            .font(.system(size: 9))
                                            .foregroundStyle(.secondary)
                                            .multilineTextAlignment(.trailing)
                                            .lineLimit(2)
                                        }

                                        Image(systemName: "chevron.down")
                                            .font(.system(size: 10, weight: .semibold))
                                            .foregroundStyle(blue)
                                    }
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 8)
                                    .contentShape(Rectangle())
                                }
                                .buttonStyle(.plain)

                                glassDivider()

                                HStack {

                                    Spacer()

                                    VStack(
                                        alignment: .trailing,
                                        spacing: 2
                                    ) {

                                        Text("Mô Tả Chi Tiết")
                                            .font(
                                                .system(
                                                    size: 11,
                                                    weight: .medium
                                                )
                                            )
                                            .foregroundStyle(.primary)

                                        Text(
                                            "Thêm mô tả bản địa hóa của ứng dụng."
                                        )
                                        .font(.system(size: 9))
                                        .foregroundStyle(.secondary)
                                    }
                                }
                                .padding(.horizontal, 10)
                                .padding(.vertical, 8)
                            }
                            .dropletGlass(radius: 18)
                        }
                    }
                    .padding(.horizontal, 12)
                    .padding(.top, 12)
                    .padding(.bottom, 25)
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
        .onChange(of: _userIntefacerStyle) { value in
            applyAppearanceMode(value)
        }
    }

    // MARK: Components

    private func sectionTitle(_ title: String) -> some View {

        Text(title)
            .font(.system(size: 15, weight: .bold))
            .foregroundStyle(.primary)
            .frame(maxWidth: .infinity, alignment: .trailing)
    }

    private func compactToggle(
        _ title: String,
        icon: String,
        value: Binding<Bool>
    ) -> some View {

        HStack(spacing: 8) {

            Spacer(minLength: 0)

            Text(title)
                .font(.system(size: 10, weight: .medium))
                .foregroundStyle(.primary)
                .lineLimit(1)
                .minimumScaleFactor(0.7)

            Image(systemName: icon)
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(blue)
                .frame(width: 19)

            Toggle("", isOn: value)
                .labelsHidden()
                .scaleEffect(0.72, anchor: .trailing)
                .frame(width: 43)
        }
        .frame(minHeight: 37)
    }

    private func glassDivider() -> some View {

        Rectangle()
            .fill(Color.primary.opacity(0.10))
            .frame(height: 0.5)
            .padding(.horizontal, 7)
    }
}

// MARK: Symbol Compatibility

private struct SignZSymbolReplaceTransition: ViewModifier {

    func body(content: Content) -> some View {

        if #available(iOS 17.0, *) {

            content
                .contentTransition(.symbolEffect(.replace))

        } else {

            content
        }
    }
}

// MARK: Liquid Glass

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
