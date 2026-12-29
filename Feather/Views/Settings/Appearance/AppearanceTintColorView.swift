//
//  AppearanceTintColorView.swift
//  Feather
//
//  Compact theme selector for SignZ.
//

import SwiftUI
import UIKit

struct AppearanceTintColorView: View {
    @AppStorage("Feather.userTintColor")
    private var _selectedColorHex: String = "#848ef9"

    private let _tintOptions: [(name: String, hex: String)] = [
        ("Default", "#848ef9"),
        ("V2", "#B496DC"),
        ("Berry", "#ff7a83"),
        ("Cool Blue", "#4161F1"),
        ("Fuchsia", "#FF00FF"),
        ("Protokolle", "#4CD964"),
        ("Aidoku", "#FF2D55"),
        ("Clock", "#FF9500"),
        ("Peculiar", "#4860e8"),
        ("Very Peculiar", "#5394F7"),
        ("Emily", "#e18aab")
    ]

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            LazyHGrid(
                rows: [GridItem(.fixed(76))],
                spacing: 8
            ) {
                ForEach(_tintOptions, id: \.hex) { option in
                    let color = Color(hex: option.hex)
                    let isSelected = _selectedColorHex == option.hex

                    VStack(spacing: 6) {
                        Circle()
                            .fill(color)
                            .frame(width: 25, height: 25)
                            .overlay {
                                Circle()
                                    .strokeBorder(
                                        Color.black.opacity(0.25),
                                        lineWidth: 1.5
                                    )
                            }

                        Text(option.name)
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                    }
                    .frame(width: 88, height: 76)
                    .background(Color(uiColor: .secondarySystemGroupedBackground))
                    .clipShape(
                        RoundedRectangle(
                            cornerRadius: 20,
                            style: .continuous
                        )
                    )
                    .overlay {
                        RoundedRectangle(
                            cornerRadius: 20,
                            style: .continuous
                        )
                        .strokeBorder(
                            isSelected ? color : .clear,
                            lineWidth: 2
                        )
                    }
                    .contentShape(Rectangle())
                    .onTapGesture {
                        _selectedColorHex = option.hex
                    }
                    .accessibilityLabel(Text(option.name))
                    .accessibilityAddTraits(isSelected ? .isSelected : [])
                }
            }
            .padding(.vertical, 2)
        }
        .frame(height: 80)
        .onChange(of: _selectedColorHex) { value in
            UIApplication.topViewController()?.view.window?.tintColor =
                UIColor(Color(hex: value))
        }
    }
}
