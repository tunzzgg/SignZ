
//
//  AppearanceTintColorView.swift
//  SignZ
//

import SwiftUI
import UIKit

struct AppearanceTintColorView: View {

    @AppStorage("Feather.userTintColor")
    private var selectedColorHex: String = "#1F63EB"

    @State private var showingInfo = false
    @State private var infoName = ""
    @State private var infoHex = ""

    private struct Theme: Identifiable {
        let name: String
        let hex: String

        var id: String { hex }
    }

    private let themes: [Theme] = [
        Theme(name: "Default", hex: "#848EF9"),
        Theme(name: "V2", hex: "#B496DC"),
        Theme(name: "Berry", hex: "#EF858A"),
        Theme(name: "Cool Blue", hex: "#4161F1"),
        Theme(name: "Fuchsia", hex: "#D946EF"),
        Theme(name: "Protokolle", hex: "#4CD964"),
        Theme(name: "Aidoku", hex: "#FF2D55"),
        Theme(name: "Clock", hex: "#FF9500"),
        Theme(name: "Peculiar", hex: "#4860E8"),
        Theme(name: "Very Peculiar", hex: "#5394F7"),
        Theme(name: "Emily", hex: "#E18AAB")
    ]

    private let blue = Color(
        red: 0.12,
        green: 0.39,
        blue: 0.92
    )

    var body: some View {

        ScrollView(.vertical, showsIndicators: false) {

            VStack(spacing: 5) {

                ForEach(themes) { theme in
                    themeRow(theme)
                }
            }
            .padding(5)
        }
        .frame(width: 124, height: 214)
        .background {

            RoundedRectangle(
                cornerRadius: 24,
                style: .continuous
            )
            .fill(.ultraThinMaterial)
            .overlay {

                RoundedRectangle(
                    cornerRadius: 24,
                    style: .continuous
                )
                .strokeBorder(
                    Color.primary.opacity(0.13),
                    lineWidth: 0.8
                )
            }
            .shadow(
                color: .black.opacity(0.06),
                radius: 14,
                y: 7
            )
        }
        .onChange(of: selectedColorHex) { value in

            UIApplication.topViewController()?
                .view.window?
                .tintColor = UIColor(Color(hex: value))
        }
        .alert(infoName, isPresented: $showingInfo) {

            Button("Đóng", role: .cancel) { }

        } message: {

            Text("Màu chủ đề: \(infoHex)")
        }
    }

    // MARK: Theme Row

    private func themeRow(_ theme: Theme) -> some View {

        let color = Color(hex: theme.hex)

        let isSelected =
            selectedColorHex.uppercased() ==
            theme.hex.uppercased()

        return HStack(spacing: 9) {

            Button {

                withAnimation(
                    .spring(
                        response: 0.30,
                        dampingFraction: 0.76
                    )
                ) {
                    selectedColorHex = theme.hex
                }

            } label: {

                Circle()
                    .fill(color)
                    .frame(width: 19, height: 19)
                    .overlay {

                        Circle()
                            .strokeBorder(
                                Color.primary.opacity(0.20),
                                lineWidth: 1
                            )
                    }
            }
            .buttonStyle(.plain)

            Button {

                infoName = theme.name
                infoHex = theme.hex
                showingInfo = true

            } label: {

                Image(systemName: "exclamationmark.circle")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(blue)
                    .frame(width: 22, height: 30)
            }
            .buttonStyle(.plain)
        }
        .frame(width: 96, height: 37)
        .padding(.horizontal, 5)
        .background {

            RoundedRectangle(
                cornerRadius: 13,
                style: .continuous
            )
            .fill(
                isSelected
                    ? blue.opacity(0.09)
                    : Color.primary.opacity(0.015)
            )
        }
        .overlay {

            RoundedRectangle(
                cornerRadius: 13,
                style: .continuous
            )
            .strokeBorder(
                isSelected
                    ? blue.opacity(0.35)
                    : Color.primary.opacity(0.07),
                lineWidth: 0.7
            )
        }
    }
}
