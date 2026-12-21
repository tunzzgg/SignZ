import SwiftUI
import UIKit

struct TabbarView: View {
    @State private var selectedTab: TabEnum = .sources

    private let accent = Color(
        red: 0.12,
        green: 0.39,
        blue: 0.92
    )

    // Chiều rộng cột tab bên phải.
    private let railWidth: CGFloat = 64

    var body: some View {
        HStack(spacing: 0) {

            // MARK: - LEFT CONTENT
            ZStack {
                // Nền khu vực nội dung đồng bộ với nền bên phải.
                Color(uiColor: .systemGroupedBackground)
                    .ignoresSafeArea()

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
                            .background(
                                Color(uiColor: .systemGroupedBackground)
                            )
                            .transition(.opacity)
                            .zIndex(1)
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color(uiColor: .systemGroupedBackground))
            .clipped()

            // MARK: - RIGHT ICON-ONLY GLASS TAB BAR
            VStack(spacing: 12) {
                Spacer(minLength: 0)

                ForEach(
                    Array(TabEnum.defaultTabs.enumerated()),
                    id: \.offset
                ) { item in
                    glassTabButton(for: item.element)
                }
            }
            .frame(width: railWidth)
            .frame(maxHeight: .infinity)
            .padding(.bottom, 28)
            // Trong suốt: chỉ các nút có nền kính.
            .background(Color.clear)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(uiColor: .systemGroupedBackground))
        .ignoresSafeArea(.keyboard, edges: .bottom)
        .tint(accent)
        .animation(.easeInOut(duration: 0.22), value: selectedTab)
    }

    // MARK: - LIQUID GLASS TAB BUTTON
    private func glassTabButton(for tab: TabEnum) -> some View {
        let isSelected = selectedTab == tab

        return Button {
            withAnimation(.spring(response: 0.32, dampingFraction: 0.78)) {
                selectedTab = tab
            }
        } label: {
            Image(systemName: isSelected ? tab.selectedIcon : tab.icon)
                .font(.system(size: 18, weight: .semibold))
                .symbolRenderingMode(.hierarchical)
                .foregroundStyle(
                    isSelected ? accent : Color.secondary
                )
                .frame(width: 44, height: 44)
                .background {
                    Circle()
                        .fill(.ultraThinMaterial)
                        .overlay {
                            Circle()
                                .strokeBorder(
                                    Color.white.opacity(
                                        isSelected ? 0.78 : 0.52
                                    ),
                                    lineWidth: 0.8
                                )
                        }
                        .shadow(
                            color: accent.opacity(isSelected ? 0.12 : 0.035),
                            radius: 7,
                            x: 0,
                            y: 3
                        )
                }
                .scaleEffect(isSelected ? 1.03 : 1.0)
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .frame(width: 48, height: 48)
        .accessibilityLabel(tab.rawValue)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
