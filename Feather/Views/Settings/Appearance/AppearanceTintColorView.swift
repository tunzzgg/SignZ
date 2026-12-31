
//
//  AppearanceTintColorView.swift
//  SignZ
//

import SwiftUI
import UIKit

struct AppearanceTintColorView: View {

    @AppStorage("Feather.userTintColor")
    private var _selectedColorHex: String = "#1F63EB"

    private let themes: [(name: String, hex: String)] = [
        ("Default", "#848EF9"),
        ("V2", "#B496DC"),
        ("Berry", "#EF858A"),
        ("Cool Blue", "#4161F1"),
        ("Fuchsia", "#D946EF"),
        ("Protokolle", "#4CD964"),
        ("Aidoku", "#FF2D55"),
        ("Clock", "#FF9500"),
        ("Peculiar", "#4860E8"),
        ("Very Peculiar", "#5394F7"),
        ("Emily", "#E18AAB")
    ]

    private let blue = Color(
        red: 0.12,
        green: 0.39,
        blue: 0.92
    )

    var body: some View {

        ScrollView(.vertical, showsIndicators: false) {

            LazyVStack(spacing: 5) {

                ForEach(themes, id: \.hex) { theme in
                    themeRow(theme)
                }
            }
            .padding(.horizontal, 2)
            .padding(.vertical, 3)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 214)
        .modifier(SignZScrollBounceCompatibility())
        .background(Color.clear)
        .onChange(of: _selectedColorHex) { value in

            UIApplication.topViewController()?
                .view.window?
                .tintColor = UIColor(Color(hex: value))
        }
    }

    // MARK: - Theme Row

    private func themeRow(
        _ theme: (name: String, hex: String)
    ) -> some View {

        let color = Color(hex: theme.hex)

        let isSelected =
            _selectedColorHex.uppercased() ==
            theme.hex.uppercased()

        return Button {

            withAnimation(
                .spring(
                    response: 0.32,
                    dampingFraction: 0.76
                )
            ) {
                _selectedColorHex = theme.hex
            }

        } label: {

            HStack(spacing: 9) {

                Circle()
                    .fill(color)
                    .frame(width: 18, height: 18)
                    .overlay {
                        Circle()
                            .strokeBorder(
                                Color.primary.opacity(0.16),
                                lineWidth: 1
                            )
                    }

                Text(theme.name)
                    .font(
                        .system(
                            size: 12,
                            weight: isSelected ? .semibold : .medium
                        )
                    )
                    .foregroundStyle(.primary)

                Spacer(minLength: 0)

                if isSelected {
                    Image(systemName: "checkmark")
                        .font(
                            .system(
                                size: 11,
                                weight: .bold
                            )
                        )
                        .foregroundStyle(blue)
                        .transition(
                            .scale.combined(with: .opacity)
                        )
                }
            }
            .padding(.horizontal, 9)
            .frame(height: 34)
            .frame(maxWidth: .infinity)
            .background {
                if isSelected {
                    RoundedRectangle(
                        cornerRadius: 11,
                        style: .continuous
                    )
                    .fill(blue.opacity(0.09))
                }
            }
            .overlay {
                RoundedRectangle(
                    cornerRadius: 11,
                    style: .continuous
                )
                .strokeBorder(
                    isSelected
                        ? blue.opacity(0.45)
                        : Color.primary.opacity(0.07),
                    lineWidth: isSelected ? 1 : 0.5
                )
            }
            .contentShape(
                RoundedRectangle(cornerRadius: 11)
            )
        }
        .buttonStyle(.plain)
        .accessibilityLabel(theme.name)
        .accessibilityAddTraits(
            isSelected ? .isSelected : []
        )
    }
}

// MARK: - iOS Compatibility

private struct SignZScrollBounceCompatibility: ViewModifier {

    func body(content: Content) -> some View {

        if #available(iOS 16.4, *) {

            content
                .scrollBounceBehavior(.basedOnSize)

        } else {

            content
        }
    }
}
