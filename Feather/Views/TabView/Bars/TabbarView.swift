//
//  TabbarView.swift
//  SignZ
//
//  Split layout: app content on the left, three circular Liquid Glass
//  navigation buttons in a separate right-side rail.
//

import SwiftUI
import UIKit

struct TabbarView: View {
    @State private var selectedTab: TabEnum = .sources

    private let accent = Color(red: 0.12, green: 0.39, blue: 0.92)
    private let sidebarWidth: CGFloat = 88

    var body: some View {
        GeometryReader { geometry in
            HStack(spacing: 0) {
                // Main content occupies the left side.
                ZStack {
                    Color(uiColor: .systemGroupedBackground)

                    selectedContent
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
                .frame(width: max(0, geometry.size.width - sidebarWidth))
                .clipped()

                // Independent white navigation rail on the right.
                VStack(spacing: 17) {
                    Spacer(minLength: 0)

                    ForEach(TabEnum.defaultTabs, id: \.self) { tab in
                        tabButton(tab)
                    }

                    Spacer(minLength: 0)
                }
                .frame(width: sidebarWidth)
                .frame(maxHeight: .infinity)
                .background(Color(uiColor: .systemBackground))
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
            .background(Color(uiColor: .systemBackground))
        }
        .tint(accent)
        .animation(.easeInOut(duration: 0.2), value: selectedTab)
    }

    @ViewBuilder
    private var selectedContent: some View {
        ForEach(TabEnum.defaultTabs, id: \.self) { tab in
            if selectedTab == tab {
                TabEnum.view(for: tab)
                    .transition(.opacity)
                    .zIndex(1)
            }
        }
    }

    private func tabButton(_ tab: TabEnum) -> some View {
        let isSelected = selectedTab == tab

        return Button {
            withAnimation(.spring(response: 0.32, dampingFraction: 0.8)) {
                selectedTab = tab
            }
        } label: {
            VStack(spacing: 5) {
                Image(systemName: isSelected ? tab.selectedIcon : tab.icon)
                    .font(.system(size: 18, weight: isSelected ? .semibold : .medium))
                    .symbolRenderingMode(.hierarchical)
                    .foregroundStyle(isSelected ? accent : Color.secondary)
                    .frame(width: 46, height: 46)
                    .background {
                        Circle()
                            .fill(.ultraThinMaterial)
                            .overlay {
                                Circle().fill(
                                    LinearGradient(
                                        colors: [
                                            Color.white.opacity(isSelected ? 0.68 : 0.48),
                                            Color.white.opacity(0.12),
                                            accent.opacity(isSelected ? 0.10 : 0.025)
                                        ],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                            }
                            .overlay {
                                Circle().strokeBorder(
                                    Color.white.opacity(isSelected ? 0.95 : 0.72),
                                    lineWidth: 1
                                )
                            }
                            .shadow(
                                color: accent.opacity(isSelected ? 0.15 : 0.045),
                                radius: 7,
                                x: 0,
                                y: 3
                            )
                    }

                Text(tab.title)
                    .font(.system(size: 9, weight: isSelected ? .semibold : .medium))
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
                    .foregroundStyle(isSelected ? accent : Color.secondary)
            }
            .frame(width: sidebarWidth)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(tab.title)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
