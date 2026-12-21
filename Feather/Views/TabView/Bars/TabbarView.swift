//
//  TabbarView.swift
//  SignZ
//
//  Two-pane layout: app content on the left, icon-only Liquid Glass tab rail on the right.
//

import SwiftUI
import UIKit

struct TabbarView: View {
    @State private var selectedTab: TabEnum = .sources

    private let accent = Color(red: 0.12, green: 0.39, blue: 0.92)
    private let railWidth: CGFloat = 76

    var body: some View {
        HStack(spacing: 0) {
            // LEFT PANE — the selected Feather screen gets its own full-width area.
            ZStack {
                Color(uiColor: .systemGroupedBackground)

                ForEach(Array(TabEnum.defaultTabs.enumerated()), id: \.offset) { item in
                    if selectedTab == item.element {
                        TabEnum.view(for: item.element)
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                            .transition(.opacity)
                            .zIndex(1)
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .clipped()

            // Subtle divider makes the two areas visually distinct.
            Rectangle()
                .fill(Color.primary.opacity(0.07))
                .frame(width: 0.5)

            // RIGHT PANE — dedicated navigation column; never overlays page content.
            VStack(spacing: 15) {
                Spacer(minLength: 0)

                ForEach(Array(TabEnum.defaultTabs.enumerated()), id: \.offset) { item in
                    tabButton(for: item.element)
                }
            }
            .padding(.bottom, 86)
            .frame(width: railWidth)
.frame(maxHeight: .infinity)
            .background {
                Rectangle()
                    .fill(.ultraThinMaterial)
                    .overlay(alignment: .leading) {
                        Rectangle()
                            .fill(Color.white.opacity(0.55))
                            .frame(width: 0.7)
                    }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(uiColor: .systemGroupedBackground))
        .ignoresSafeArea(.keyboard, edges: .bottom)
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
                                        Color.white.opacity(isSelected ? 0.70 : 0.48),
                                        Color.white.opacity(0.16),
                                        accent.opacity(isSelected ? 0.12 : 0.035)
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
                            color: accent.opacity(isSelected ? 0.18 : 0.07),
                            radius: isSelected ? 10 : 6,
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
