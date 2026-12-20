
//
//  TabbarView.swift
//  SignZ
//
//  Vertical Liquid Glass Navigation
//  Removes the original bottom tab bar.
//

import SwiftUI
import UIKit

struct TabbarView: View {

    @State private var selectedTab: TabEnum = .sources

    private let accent = Color(
        red: 0.12,
        green: 0.39,
        blue: 0.92
    )

    var body: some View {

        ZStack {

            // MARK: Original Feather Screens

            ForEach(TabEnum.defaultTabs, id: \.self) { tab in

                if selectedTab == tab {

                    TabEnum.view(for: tab)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .transition(.opacity)
                        .zIndex(0)
                }
            }

        }
        .overlay(alignment: .bottomTrailing) {

            // MARK: Liquid Glass Navigation

            verticalGlassTabBar
                .padding(.trailing, 8)
                .padding(.bottom, 34)
                .zIndex(10)
        }
        .tint(accent)
        .animation(
            .easeInOut(duration: 0.22),
            value: selectedTab
        )
    }

    // MARK: - Vertical Liquid Glass Bar

    private var verticalGlassTabBar: some View {

        VStack(spacing: 5) {

            ForEach(TabEnum.defaultTabs, id: \.self) { tab in

                let isSelected = selectedTab == tab

                Button {

                    withAnimation(
                        .spring(
                            response: 0.35,
                            dampingFraction: 0.8
                        )
                    ) {
                        selectedTab = tab
                    }

                } label: {

                    VStack(spacing: 5) {

                        Image(
                            systemName: isSelected
                                ? tab.selectedIcon
                                : tab.icon
                        )
                        .font(
                            .system(
                                size: 21,
                                weight: isSelected
                                    ? .semibold
                                    : .medium
                            )
                        )
                        .symbolRenderingMode(.hierarchical)

                        Text(tab.title)
                            .font(
                                .system(
                                    size: 10,
                                    weight: isSelected
                                        ? .semibold
                                        : .medium
                                )
                            )
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                    }
                    .foregroundStyle(
                        isSelected
                            ? accent
                            : Color.secondary
                    )
                    .frame(maxWidth: .infinity)
                    .frame(height: 61)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(tab.title)
                .accessibilityAddTraits(
                    isSelected ? .isSelected : []
                )
            }
        }
        .padding(.horizontal, 5)
        .padding(.vertical, 8)
        .frame(width: 76)
        .background {

            Capsule()
                .fill(.ultraThinMaterial)
                .overlay {

                    Capsule()
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color.white.opacity(0.25),
                                    Color.white.opacity(0.08),
                                    Color.clear
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                }
                .overlay {

                    Capsule()
                        .strokeBorder(
                            Color.white.opacity(0.5),
                            lineWidth: 1
                        )
                }
                .shadow(
                    color: .black.opacity(0.10),
                    radius: 16,
                    x: 0,
                    y: 6
                )
        }
    }
}
