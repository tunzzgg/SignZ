//
//  TabbarView.swift
//  SignZ
//
//  Icon-only circular Liquid Glass tab bar anchored to the bottom-right.
//

import SwiftUI
import UIKit

struct TabbarView: View {
    @State private var selectedTab: TabEnum = .sources
    private let accent = Color(red: 0.12, green: 0.39, blue: 0.92)

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Current Feather page.
                ZStack {
                    ForEach(TabEnum.defaultTabs, id: \.self) { tab in
                        if selectedTab == tab {
                            TabEnum.view(for: tab)
                                .frame(maxWidth: .infinity, maxHeight: .infinity)
                                .transition(.opacity)
                                .zIndex(0)
                        }
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)

                // Anchor the compact icon rail to the actual bottom-right
                // of the available screen area, not the content's intrinsic height.
                VStack(spacing: 12) {
                    ForEach(TabEnum.defaultTabs, id: \.self) { tab in
                        iconButton(for: tab)
                    }
                }
                .padding(.trailing, 12)
                .position(
                    x: geometry.size.width - 38,
                    y: geometry.size.height - 105
                )
                .zIndex(20)
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
            .background(Color(uiColor: .systemBackground))
        }
        .ignoresSafeArea(edges: .bottom)
        .safeAreaInset(edge: .trailing, spacing: 0) {
            Color.clear
                .frame(width: 76)
                .accessibilityHidden(true)
        }
        .tint(accent)
        .animation(.easeInOut(duration: 0.2), value: selectedTab)
    }

    private func iconButton(for tab: TabEnum) -> some View {
        let isSelected = selectedTab == tab

        return Button {
            withAnimation(.spring(response: 0.32, dampingFraction: 0.78)) {
                selectedTab = tab
            }
        } label: {
            Image(systemName: isSelected ? tab.selectedIcon : tab.icon)
                .font(.system(size: 19, weight: isSelected ? .semibold : .medium))
                .symbolRenderingMode(.hierarchical)
                .foregroundStyle(isSelected ? accent : Color.secondary)
                .frame(width: 48, height: 48)
                .background {
                    Circle()
                        .fill(.ultraThinMaterial)
                        .overlay {
                            Circle().fill(
                                LinearGradient(
                                    colors: [
                                        Color.white.opacity(isSelected ? 0.58 : 0.40),
                                        Color.white.opacity(0.10),
                                        accent.opacity(isSelected ? 0.11 : 0.025)
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                        }
                        .overlay {
                            Circle().strokeBorder(
                                Color.white.opacity(isSelected ? 0.90 : 0.68),
                                lineWidth: 1
                            )
                        }
                        .shadow(
                            color: accent.opacity(isSelected ? 0.17 : 0.055),
                            radius: 8,
                            x: 0,
                            y: 3
                        )
                }
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        // Keep VoiceOver labels even though visible text labels are removed.
        .accessibilityLabel(tab.title)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
