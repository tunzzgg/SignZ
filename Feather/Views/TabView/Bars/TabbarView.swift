
import SwiftUI
import UIKit

struct TabbarView: View {
    @State private var selectedTab: TabEnum = .sources

    private let accent = Color(
        red: 0.12,
        green: 0.39,
        blue: 0.92
    )

    private let railWidth: CGFloat = 76

    var body: some View {
        HStack(spacing: 0) {

            // MARK: - LEFT CONTENT
            ZStack {
                Color(uiColor: .systemGroupedBackground)

                ForEach(
                    Array(TabEnum.defaultTabs.enumerated()),
                    id: \.offset
                ) { item in
                    if selectedTab == item.element {
                        TabEnum.view(for: item.element)
                            .frame(
                                maxWidth: .infinity,
                                maxHeight: .infinity
                            )
                            .transition(.opacity)
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .clipped()

            // MARK: - RIGHT GLASS TAB BAR
            VStack(spacing: 22) {
                Spacer(minLength: 0)

                ForEach(
                    Array(TabEnum.defaultTabs.enumerated()),
                    id: \.offset
                ) { item in
                    glassTabButton(for: item.element)
                }
            }
            .padding(.horizontal, 10)
            .padding(.bottom, 24)
            .frame(
                width: railWidth,
                maxHeight: .infinity
            )
            .background(Color.clear)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(uiColor: .systemGroupedBackground))
        .ignoresSafeArea(.keyboard, edges: .bottom)
        .tint(accent)
        .animation(.easeInOut(duration: 0.22), value: selectedTab)
    }

    // MARK: - GLASS BUTTON
    private func glassTabButton(for tab: TabEnum) -> some View {
        let isSelected = selectedTab == tab

        return Button {
            withAnimation(.spring(response: 0.32, dampingFraction: 0.78)) {
                selectedTab = tab
            }
        } label: {
            Image(systemName: isSelected ? tab.selectedIcon : tab.icon)
                .font(.system(size: 23, weight: .semibold))
                .symbolRenderingMode(.hierarchical)
                .foregroundStyle(
                    isSelected ? accent : Color.secondary
                )
                .frame(width: 56, height: 56)
                .background {
                    Circle()
                        .fill(.ultraThinMaterial)
                        .overlay {
                            Circle()
                                .strokeBorder(
                                    Color.white.opacity(
                                        isSelected ? 0.85 : 0.55
                                    ),
                                    lineWidth: 1
                                )
                        }
                        .shadow(
                            color: accent.opacity(isSelected ? 0.14 : 0.04),
                            radius: 12,
                            x: 0,
                            y: 5
                        )
                }
                .scaleEffect(isSelected ? 1.04 : 1.0)
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(tab.rawValue)
    }
}
