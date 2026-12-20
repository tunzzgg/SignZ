
//
//  TabbarView.swift
//  SignZ
//
//  SignZ Liquid Glass Tab Bar
//  Preserves original Feather destinations.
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

        .safeAreaInset(edge: .bottom, spacing: 0) {
            signZTabBar
                .padding(.horizontal, 18)
                .padding(.top, 8)
                .padding(.bottom, 5)
        }
    }

    // MARK: - SignZ Liquid Glass Tab Bar

    private var signZTabBar: some View {

        HStack(spacing: 8) {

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

                    VStack(spacing: 6) {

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
                                    : .regular
                            )
                        )
                        .symbolRenderingMode(.hierarchical)
                        .scaleEffect(isSelected ? 1.08 : 1.0)

                        Text(tab.title)
                            .font(
                                .system(
                                    size: 12,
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
                    .frame(height: 58)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(tab.title)
            }
        }

        // Glass material
        .padding(.horizontal, 12)
        .padding(.vertical, 5)
        .background {

            Capsule()
                .fill(.ultraThinMaterial)

        }

        // Glass border and light reflection
        .overlay {

            Capsule()
                .strokeBorder(
                    LinearGradient(
                        colors: [
                            Color.white.opacity(0.85),
                            Color.white.opacity(0.25),
                            accent.opacity(0.12),
                            Color.white.opacity(0.55)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )
        }

        // Soft glass highlight
        .overlay(alignment: .top) {

            Capsule()
                .fill(
                    LinearGradient(
                        colors: [
                            Color.white.opacity(0.35),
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
            color: .black.opacity(0.09),
            radius: 16,
            x: 0,
            y: 7
        )
    }
}
