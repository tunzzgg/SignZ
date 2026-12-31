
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

        ScrollView(.vertical, showsIndicators: true) {

            LazyVStack(spacing: 2) {

                ForEach(themes, id: \.hex) { theme in

                    themeRow(theme)
                }
            }
            .padding(3)
        }
        .frame(width: 235)
        .frame(height: 188)
        .background(Color.clear)
        .onChange(of: _selectedColorHex) { value in

            UIApplication.topViewController()?
                .view.window?
                .tintColor = UIColor(Color(hex: value))
        }
    }

    // MARK: Theme Row

    private func themeRow(
        _ theme: (name: String, hex: String)
    ) -> some View {

        let color = Color(hex: theme.hex)

        let isSelected =
            _selectedColorHex.uppercased() == theme.hex.uppercased()

        return HStack(spacing: 5) {

            // Select color

            Button {

                withAnimation(
                    .spring(
                        response: 0.30,
                        dampingFraction: 0.76
                    )
                ) {
                    _selectedColorHex = theme.hex
                }

            } label: {

                HStack(spacing: 7) {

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

                    if isSelected {

                        Image(systemName: "checkmark")
                            .font(
                                .system(size: 10, weight: .bold)
                            )
                            .foregroundStyle(blue)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .frame(height: 29)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            // Information

            SignZInfoButton(
                title: theme.name,
                message: "Chủ đề màu \(theme.name). Chạm vào chấm màu để áp dụng chủ đề này cho giao diện SignZ."
            )
        }
        .padding(.horizontal, 7)
        .frame(height: 31)
        .frame(maxWidth: .infinity)
        .background {

            if isSelected {

                RoundedRectangle(
                    cornerRadius: 10,
                    style: .continuous
                )
                .fill(blue.opacity(0.07))
            }
        }
        .overlay {

            RoundedRectangle(
                cornerRadius: 10,
                style: .continuous
            )
            .strokeBorder(
                isSelected
                    ? blue.opacity(0.35)
                    : Color.primary.opacity(0.06),
                lineWidth: 0.6
            )
        }
    }
}
