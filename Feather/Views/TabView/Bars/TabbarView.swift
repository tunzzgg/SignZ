
//
//  TabbarView.swift
//  SignZ
//
//  SignZ Vertical Liquid Glass Navigation
//  Original Feather destinations are preserved.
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

    init() {
        UITabBar.appearance().isHidden = true
        UITabBar.appearance().backgroundColor = .clear
        UITabBar.appearance().barTintColor = .clear
    }

    var body: some View {

        TabView(selection: $selectedTab) {

            ForEach(TabEnum.defaultTabs, id: \.self) { tab in

                TabEnum.view(for: tab)
                    .tag(tab)
                    .tabItem {
                        Label(
                            tab.title,
                            systemImage: tab.icon
                        )
                    }
            }
        }
        .toolbar(.hidden, for: .tabBar)
        .toolbarBackground(.hidden, for: .tabBar)
        .tint(accent)

        // Vertical navigation on the right side.
        .safeAreaInset(edge: .trailing, spacing: 0) {

            signZSideBar
                .frame(width: 78)
                .frame(maxHeight: .infinity)
                .padding(.trailing, 7)
                .padding(.vertical, 12)
                .background(Color.clear)
        }
    }

    // MARK: - Vertical Liquid Glass Sidebar

    private var signZSideBar: some View {

        VStack(spacing: 8) {

            ForEach(TabEnum.defaultTabs, id: \.self) { tab in

                let isSelected = selectedTab == tab

                Button {

                    guard selectedTab != tab else { return }

                    withAnimation(
                        .spring(
                            response: 0.35,
                            dampingFraction: 0.76
                        )
                    ) {
                        selectedTab = tab
                    }

                } label: {

                    VStack(spacing: 7) {

                        Image(
                            systemName: isSelected
                                ? tab.selectedIcon
                                : tab.icon
                        )
                        .font(
                            .system(
                                size: 22,
                                weight: isSelected
                                    ? .semibold
                                    : .regular
                            )
                        )
                        .symbolRenderingMode(.hierarchical)
                        .scaleEffect(isSelected ? 1.10 : 1.0)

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
                            .minimumScaleFactor(0.75)
                    }
                    .foregroundStyle(
                        isSelected
                            ? accent
                            : Color.secondary
                    )
                    .frame(maxWidth: .infinity)
                    .frame(height: 65)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(tab.title)
            }
        }
        .padding(.horizontal, 5)
        .padding(.vertical, 9)

        // Liquid Glass background
        .background {
            Capsule()
                .fill(.ultraThinMaterial)
        }

        // Reflective glass border
        .overlay {
            Capsule()
                .strokeBorder(
                    LinearGradient(
                        colors: [
                            Color.white.opacity(0.9),
                            Color.white.opacity(0.25),
                            accent.opacity(0.12),
                            Color.white.opacity(0.65)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )
        }

        // Top glass highlight
        .overlay(alignment: .top) {
            Capsule()
                .fill(
                    LinearGradient(
                        colors: [
                            Color.white.opacity(0.30),
                            Color.clear
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .padding(2)
                .allowsHitTesting(false)
        }

        // Floating shadow
        .shadow(
            color: .black.opacity(0.10),
            radius: 16,
            x: -4,
            y: 5
        )
    }
}
