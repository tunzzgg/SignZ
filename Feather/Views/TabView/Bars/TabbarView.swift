
//
//  TabbarView.swift
//  SignZ
//
//  Liquid Glass Vertical Tab Bar
//  Preserves Feather navigation and destinations.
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

        TabView(selection: $selectedTab) {

            ForEach(TabEnum.defaultTabs, id: \.self) { tab in

                TabEnum.view(for: tab)
                    .tag(tab)
                    .tabItem {
                        Label(tab.title, systemImage: tab.icon)
                    }
            }
        }
        .toolbar(.hidden, for: .tabBar)
        .tint(accent)
        .overlay(alignment: .bottomTrailing) {

            verticalGlassTabBar
                .padding(.trailing, 8)
                .padding(.bottom, 34)
        }
    }

    // MARK: - Vertical Liquid Glass Tab Bar

    private var verticalGlassTabBar: some View {

        VStack(spacing: 5) {

            ForEach(TabEnum.defaultTabs, id: \.self) { tab in

                let isSelected = selectedTab == tab

                Button {
                    withAnimation(
                        .spring(
                            response: 0.35,
                            dampingFraction: 0.78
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
                                    Color.white.opacity(0.28),
                                    Color.white.opacity(0.06),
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
                            Color.white.opacity(0.55),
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
        .animation(
            .spring(response: 0.35, dampingFraction: 0.8),
            value: selectedTab
        )
    }
}
