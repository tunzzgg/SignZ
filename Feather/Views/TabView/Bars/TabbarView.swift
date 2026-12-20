//
//  TabbarView.swift
//  SignZ
//
//  Smaller floating vertical navigation.
//

import SwiftUI
import UIKit

struct TabbarView: View {
    @State private var selectedTab: TabEnum = .sources
    private let accent = Color(red: 0.12, green: 0.39, blue: 0.92)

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
        // Keep a slim clear rail for the floating tab bar.
        .safeAreaInset(edge: .trailing, spacing: 0) {
            Color.clear
                .frame(width: 76)
                .accessibilityHidden(true)
        }
        .overlay(alignment: .bottomTrailing) {
            compactGlassTabBar
                .padding(.trailing, 5)
                .padding(.bottom, 18)
                .zIndex(10)
        }
        .tint(accent)
        .animation(.easeInOut(duration: 0.2), value: selectedTab)
    }

    private var compactGlassTabBar: some View {
        VStack(spacing: 0) {
            ForEach(TabEnum.defaultTabs, id: \.self) { tab in
                let isSelected = selectedTab == tab

                Button {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.84)) {
                        selectedTab = tab
                    }
                } label: {
                    VStack(spacing: 2) {
                        Image(systemName: isSelected ? tab.selectedIcon : tab.icon)
                            .font(.system(size: 15, weight: isSelected ? .semibold : .regular))
                            .symbolRenderingMode(.hierarchical)

                        Text(tab.title)
                            .font(.system(size: 8, weight: isSelected ? .semibold : .medium))
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                    }
                    .foregroundStyle(isSelected ? accent : Color.secondary)
                    .frame(maxWidth: .infinity)
                    .frame(height: 43)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(tab.title)
                .accessibilityAddTraits(isSelected ? .isSelected : [])
            }
        }
        .padding(.horizontal, 3)
        .padding(.vertical, 5)
        .frame(width: 54)
        .background {
            Capsule()
                .fill(.ultraThinMaterial)
                .overlay {
                    Capsule().strokeBorder(Color.white.opacity(0.48), lineWidth: 0.7)
                }
                .shadow(color: .black.opacity(0.07), radius: 9, x: 0, y: 3)
        }
    }
}
