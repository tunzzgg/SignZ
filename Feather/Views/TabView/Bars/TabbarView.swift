//
//  TabbarView.swift
//  SignZ
//
//  Two-pane layout: app content on the left and an opaque icon-only
//  Liquid Glass navigation rail on the right.
//

import SwiftUI
import UIKit

struct TabbarView: View {
    @State private var selectedTab: TabEnum = .sources

    private let accent = Color(red: 0.12, green: 0.39, blue: 0.92)
    private let railWidth: CGFloat = 72
    private let pageBackground = Color(uiColor: .systemGroupedBackground)

    var body: some View {
        HStack(spacing: 0) {
            // LEFT PANE: selected Feather screen. It owns its own scroll area
            // and cannot be covered by the navigation controls.
            ZStack {
                pageBackground

                ForEach(TabEnum.defaultTabs, id: \.self) { tab in
                    if selectedTab == tab {
                        TabEnum.view(for: tab)
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                            .transition(.opacity)
                            .zIndex(1)
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .clipped()

            // RIGHT PANE: transparent rail; only the circular buttons
            // have a material surface. The controls sit at the lower-right.
            VStack(spacing: 13) {
                Spacer(minLength: 0)

                ForEach(TabEnum.defaultTabs, id: \.self) { tab in
                    tabButton(for: tab)
                }

                // Keeps the bottom of the rail clear of the home indicator.
                Spacer().frame(height: 12)
            }
            .frame(width: railWidth)
            .frame(maxHeight: .infinity)
            .background(Color.clear)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(pageBackground.ignoresSafeArea())
        .tint(accent)
        .animation(.easeInOut(duration: 0.2), value: selectedTab)
    }

    private func tabButton(for tab: TabEnum) -> some View {
        let isSelected = selectedTab == tab

        return Button {
            withAnimation(.spring(response: 0.32, dampingFraction: 0.78)) {
                selectedTab = tab
            }
        } label: {
            Image(systemName: isSelected ? tab.selectedIcon : tab.icon)
                .font(.system(size: 20, weight: isSelected ? .semibold : .medium))
                .symbolRenderingMode(.hierarchical)
                .foregroundStyle(isSelected ? accent : Color.secondary)
                .frame(width: 50, height: 50)
                .background {
                    Circle()
                        .fill(.ultraThinMaterial)
                        .overlay {
                            Circle().fill(
                                LinearGradient(
                                    colors: [
                                        Color.white.opacity(isSelected ? 0.58 : 0.42),
                                        Color.white.opacity(0.12),
                                        accent.opacity(isSelected ? 0.10 : 0.035)
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                        }
                        .overlay {
                            Circle().strokeBorder(
                                Color.white.opacity(isSelected ? 0.88 : 0.68),
                                lineWidth: 1
                            )
                        }
                        .shadow(
                            color: accent.opacity(isSelected ? 0.17 : 0.07),
                            radius: 8,
                            x: 0,
                            y: 3
                        )
                }
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(tab.title)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
