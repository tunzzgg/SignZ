
import SwiftUI
import UIKit

struct TabbarView: View {
    @State private var selectedTab: TabEnum = .sources

    private let accent = Color(
        red: 0.12,
        green: 0.39,
        blue: 0.92
    )

    var body: some View {
        TabView(selection: $selectedTab) {
            ForEach(TabEnum.defaultTabs, id: \.self) { tab in
                TabEnum.view(for: tab)
                    .tabItem {
                        Label(tab.title, systemImage: tab.icon)
                    }
                    .tag(tab)
            }
        }
        .toolbar(.hidden, for: .tabBar)
        .tint(accent)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            signZTabBar
                .background(Color.clear)
        }
    }

    private var signZTabBar: some View {
        HStack(spacing: 8) {
            ForEach(TabEnum.defaultTabs, id: \.self) { tab in
                let isSelected = selectedTab == tab

                Button {
                    withAnimation(
                        .spring(
                            response: 0.30,
                            dampingFraction: 0.78
                        )
                    ) {
                        selectedTab = tab
                    }
                } label: {
                    VStack(spacing: 5) {
                        Image(
                            systemName: isSelected
                                ? tab.selectedIcon
                                : tab.icon
                        )
                        .font(
                            .system(
                                size: 18,
                                weight: isSelected ? .semibold : .medium
                            )
                        )
                        .symbolRenderingMode(.hierarchical)

                        Text(tab.title)
                            .font(
                                .system(
                                    size: 10,
                                    weight: isSelected ? .semibold : .medium
                                )
                            )
                            .lineLimit(1)
                    }
                    .foregroundStyle(
                        isSelected ? accent : Color.secondary
                    )
                    .frame(maxWidth: .infinity)
                    .frame(height: 48)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(tab.title)
                .accessibilityAddTraits(
                    isSelected ? .isSelected : []
                )
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 7)
        .background(.ultraThinMaterial, in: Capsule())
        .overlay {
            Capsule()
                .strokeBorder(
                    Color.primary.opacity(0.08),
                    lineWidth: 1
                )
        }
        .shadow(
            color: .black.opacity(0.08),
            radius: 18,
            x: 0,
            y: 6
        )
        .padding(.horizontal, 22)
        .padding(.top, 7)
        .padding(.bottom, 5)
    }
}
