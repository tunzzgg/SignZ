//
//  TabbarView.swift
//  SignZ
//
//  Three separate circular Liquid Glass navigation buttons.
//

import SwiftUI
import UIKit

struct TabbarView: View {
    @State private var selectedTab: TabEnum = .sources
    private let accent = Color(red: 0.12, green: 0.39, blue: 0.92)

    var body: some View {
        ZStack {
            ForEach(TabEnum.defaultTabs, id: \\.self) { tab in
                if selectedTab == tab {
                    TabEnum.view(for: tab)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .transition(.opacity)
                        .zIndex(0)
                }
            }
        }
        .safeAreaInset(edge: .trailing, spacing: 0) {
            Color.clear
                .frame(width: 76)
                .accessibilityHidden(true)
        }
        .overlay(alignment: .bottomTrailing) {
            circularGlassTabBar
                .padding(.trailing, 8)
                .padding(.bottom, 22)
                .zIndex(10)
        }
        .tint(accent)
        .animation(.easeInOut(duration: 0.2), value: selectedTab)
    }

    private var circularGlassTabBar: some View {
        VStack(spacing: 11) {
            ForEach(TabEnum.defaultTabs, id: \\.self) { tab in
                let isSelected = selectedTab == tab

                Button {
                    withAnimation(.spring(response: 0.32, dampingFraction: 0.78)) {
                        selectedTab = tab
                    }
                } label: {
                    VStack(spacing: 3) {
                        Image(systemName: isSelected ? tab.selectedIcon : tab.icon)
                            .font(.system(size: 18, weight: isSelected ? .semibold : .medium))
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
                                                    Color.white.opacity(isSelected ? 0.48 : 0.32),
                                                    Color.white.opacity(0.08),
                                                    accent.opacity(isSelected ? 0.09 : 0.025)
                                                ],
                                                startPoint: .topLeading,
                                                endPoint: .bottomTrailing
                                            )
                                        )
                                    }
                                    .overlay {
                                        Circle().strokeBorder(
                                            Color.white.opacity(isSelected ? 0.82 : 0.58),
                                            lineWidth: 1
                                        )
                                    }
                                    .shadow(
                                        color: accent.opacity(isSelected ? 0.16 : 0.06),
                                        radius: 8, x: 0, y: 3
                                    )
                            }

                        Text(tab.title)
                            .font(.system(size: 8, weight: isSelected ? .semibold : .medium))
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                            .foregroundStyle(isSelected ? accent : Color.secondary)
                    }
                    .frame(width: 56)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(tab.title)
                .accessibilityAddTraits(isSelected ? .isSelected : [])
            }
        }
        .padding(.vertical, 5)
        .padding(.horizontal, 2)
    }
}
