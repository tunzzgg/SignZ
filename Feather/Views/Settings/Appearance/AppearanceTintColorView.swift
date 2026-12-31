
//
//  AppearanceTintColorView.swift
//  SignZ
//

import SwiftUI
import UIKit

struct AppearanceTintColorView: View {

    @AppStorage("Feather.userTintColor")
    private var selectedColorHex = "#1F63EB"

    @State private var showInfo = false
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

            LazyVStack(spacing: 5) {

                ForEach(themes) { theme in
                    themeRow(theme)
                }
            }
            .padding(6)
        }
        // Khung chỉ ôm sát nội dung
        .frame(width: 112, height: 174)
        .background {

            RoundedRectangle(
                cornerRadius: 21,
                style: .continuous
            )
            .fill(.ultraThinMaterial)
            .overlay {

                RoundedRectangle(
                    cornerRadius: 21,
                    style: .continuous
                )
                .strokeBorder(
                    Color.primary.opacity(0.13),
                    lineWidth: 0.7
                )
            }
            .shadow(
                color: .black.opacity(0.045),
                radius: 10,
                y: 5
            )
        }
        .onChange(of: selectedColorHex) { value in

            UIApplication.topViewController()?
                .view.window?
                .tintColor = UIColor(Color(hex: value))
        }
        .alert(infoName, isPresented: $showInfo) {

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

        return HStack(spacing: 8) {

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
                showInfo = true

            } label: {

                Image(systemName: "exclamationmark.circle")
                    .font(
                        .system(size: 17, weight: .semibold)
                    )
                    .foregroundStyle(blue)
                    .frame(width: 22, height: 30)
            }
            .buttonStyle(.plain)
        }
        .frame(width: 94, height: 37)
        .background {

            RoundedRectangle(
                cornerRadius: 12,
                style: .continuous
            )
            .fill(
                isSelected
                    ? blue.opacity(0.08)
                    : Color.primary.opacity(0.015)
            )
        }
        .overlay {

            RoundedRectangle(
                cornerRadius: 12,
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
