//
//  TabbarView.swift
//  SignZ
//
//  Compact vertical Liquid Glass navigation.
//

import SwiftUI
import UIKit

struct TabbarView: View {
    @State private var selectedTab: TabEnum = .sources
    private let accent = Color(red: 0.12, green: 0.39, blue: 0.92)
    private let reservedTrailingSpace: CGFloat = 68

    var body: some View {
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
        // Reserve layout space so the floating bar does not cover page content.
        .safeAreaInset(edge: .trailing, spacing: 0) {
            Color.clear
                .frame(width: reservedTrailingSpace)
                .accessibilityHidden(true)
        }
        .overlay(alignment: .bottomTrailing) {
            verticalGlassTabBar
                .padding(.trailing, 7)
                .padding(.bottom, 24)
                .zIndex(10)
        }
        .tint(accent)
        .animation(.easeInOut(duration: 0.22), value: selectedTab)
    }

    private var verticalGlassTabBar: some View {
        VStack(spacing: 2) {
            ForEach(TabEnum.defaultTabs, id: \.self) { tab in
                let isSelected = selectedTab == tab

                Button {
                    withAnimation(.spring(response: 0.32, dampingFraction: 0.82)) {
                        selectedTab = tab
                    }
                } label: {
                    VStack(spacing: 3) {
                        Image(systemName: isSelected ? tab.selectedIcon : tab.icon)
                            .font(.system(size: 18, weight: isSelected ? .semibold : .medium))
                            .symbolRenderingMode(.hierarchical)

                        Text(tab.title)
                            .font(.system(size: 9, weight: isSelected ? .semibold : .medium))
                            .lineLimit(1)
                            .minimumScaleFactor(0.75)
                    }
                    .foregroundStyle(isSelected ? accent : Color.secondary)
                    .frame(maxWidth: .infinity)
                    .frame(height: 49)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(tab.title)
                .accessibilityAddTraits(isSelected ? .isSelected : [])
            }
        }
        .padding(.horizontal, 4)
        .padding(.vertical, 6)
        .frame(width: 62)
        .background {
            Capsule()
                .fill(.ultraThinMaterial)
                .overlay {
                    Capsule().fill(
                        LinearGradient(
                            colors: [
                                Color.white.opacity(0.22),
                                Color.white.opacity(0.06),
                                Color.clear
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                }
                .overlay {
                    Capsule().strokeBorder(Color.white.opacity(0.48), lineWidth: 0.8)
                }
                .shadow(color: .black.opacity(0.08), radius: 12, x: 0, y: 4)
        }
    }
}
