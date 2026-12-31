
//
//  AppearanceTintColorView.swift
//  SignZ
//

import SwiftUI
import UIKit

struct AppearanceTintColorView: View {

    @AppStorage("Feather.userTintColor")
    private var _selectedColorHex = "#1F63EB"

    @State private var showInfo = false
    @State private var selectedInfo = ""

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

            LazyVStack(spacing: 3) {

                ForEach(themes, id: \.hex) { theme in

                    themeRow(theme)
                }
            }
            .padding(.horizontal, 5)
            .padding(.vertical, 4)
        }
        .frame(maxWidth: .infinity)
        .background(Color.clear)
        .onChange(of: _selectedColorHex) { value in

            UIApplication.topViewController()?
                .view.window?
                .tintColor = UIColor(Color(hex: value))
        }
        .alert("Chủ đề", isPresented: $showInfo) {

            Button("Đóng", role: .cancel) { }

        } message: {

            Text(selectedInfo)
        }
    }

    // MARK: - Theme Row

    private func themeRow(
        _ theme: (name: String, hex: String)
    ) -> some View {

        let color = Color(hex: theme.hex)

        let isSelected =
            _selectedColorHex.uppercased() == theme.hex.uppercased()

        return Button {

            withAnimation(
                .spring(
                    response: 0.28,
                    dampingFraction: 0.76
                )
            ) {

                _selectedColorHex = theme.hex
            }

        } label: {

            HStack(spacing: 5) {

                Circle()
                    .fill(color)
                    .frame(width: 19, height: 19)
                    .overlay {

                        Circle()
                            .strokeBorder(
                                Color.primary.opacity(0.16),
                                lineWidth: 1
                            )
                    }

                Spacer(minLength: 0)

                Button {

                    selectedInfo = theme.name
                    showInfo = true

                } label: {

                    Image(systemName: "exclamationmark.circle")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(blue)
                        .frame(width: 27, height: 30)
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 9)
            .frame(height: 34)
            .frame(maxWidth: .infinity)
            .background {

                RoundedRectangle(
                    cornerRadius: 11,
                    style: .continuous
                )
                .fill(
                    isSelected
                        ? blue.opacity(0.08)
                        : Color.clear
                )
            }
            .overlay {

                RoundedRectangle(
                    cornerRadius: 11,
                    style: .continuous
                )
                .strokeBorder(
                    isSelected
                        ? blue.opacity(0.4)
                        : Color.primary.opacity(0.07),
                    lineWidth: isSelected ? 0.9 : 0.5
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
