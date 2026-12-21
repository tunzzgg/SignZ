import SwiftUI
import UIKit

struct TabbarView: View {
    @State private var selectedTab: TabEnum = .sources

    @AppStorage("feather.selectedCert")
    private var selectedCert: Int = 0

    @FetchRequest(
        entity: CertificatePair.entity(),
        sortDescriptors: [
            NSSortDescriptor(
                keyPath: \\CertificatePair.date,
                ascending: false
            )
        ],
        animation: .snappy
    )
    private var certificates: FetchedResults<CertificatePair>

    private let accent = Color(red: 0.12, green: 0.39, blue: 0.92)
    private let railWidth: CGFloat = 64

    var body: some View {
        HStack(spacing: 0) {
            ZStack {
                Color(uiColor: .systemGroupedBackground)
                    .ignoresSafeArea()

                ForEach(Array(TabEnum.defaultTabs.enumerated()), id: \\.offset) { item in
                    if selectedTab == item.element {
                        TabEnum.view(for: item.element)
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                            .background(Color(uiColor: .systemGroupedBackground))
                            .transition(.opacity)
                            .zIndex(1)
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color(uiColor: .systemGroupedBackground))
            .clipped()

            VStack(spacing: 12) {
                Spacer(minLength: 0)

                ForEach(Array(TabEnum.defaultTabs.enumerated()), id: \\.offset) { item in
                    glassTabButton(for: item.element)
                }
            }
            .frame(width: railWidth)
            .frame(maxHeight: .infinity)
            .padding(.bottom, 28)
            .background(Color.clear)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(uiColor: .systemGroupedBackground))
        .ignoresSafeArea(.keyboard, edges: .bottom)
        .tint(accent)
        .animation(.easeInOut(duration: 0.22), value: selectedTab)
    }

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
                .foregroundStyle(isSelected ? accent : Color.secondary)
                .frame(width: 44, height: 44)
                .background {
                    Circle()
                        .fill(.ultraThinMaterial)
                        .overlay {
                            Circle().strokeBorder(
                                Color.white.opacity(isSelected ? 0.78 : 0.52),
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
                .overlay(alignment: .topTrailing) {
                    if tab == .certificates {
                        certificateDaysBadge
                            .offset(x: 7, y: -7)
                    }
                }
                .scaleEffect(isSelected ? 1.03 : 1.0)
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .frame(width: 48, height: 48)
        .accessibilityLabel(accessibilityTitle(for: tab))
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    @ViewBuilder
    private var certificateDaysBadge: some View {
        if certificates.indices.contains(selectedCert) {
            let certificate = certificates[selectedCert]

            if certificate.revoked == true {
                badgeView(text: "!", color: .red)
            } else if let expiration = certificate.expiration {
                let timeLeft = expiration.timeIntervalSinceNow
                let daysLeft = Int(timeLeft / 86_400)

                badgeView(
                    text: timeLeft <= 0 ? "0" : "\\(max(0, daysLeft))",
                    color: timeLeft <= 0
                        ? .red
                        : Color.expiration(days: daysLeft)
                )
            }
        }
    }

    private func badgeView(text: String, color: Color) -> some View {
        Text(text)
            .font(.system(size: 9, weight: .bold))
            .foregroundStyle(.white)
            .padding(.horizontal, 5)
            .frame(minWidth: 17, minHeight: 17)
            .background(color, in: Capsule())
            .overlay {
                Capsule()
                    .strokeBorder(Color.white.opacity(0.8), lineWidth: 1)
            }
            .accessibilityLabel(text == "!" ? "Certificate revoked" : "\\(text) days remaining")
    }

    private func accessibilityTitle(for tab: TabEnum) -> String {
        if tab == .certificates,
           certificates.indices.contains(selectedCert),
           certificates[selectedCert].revoked == true {
            return "\\(tab.rawValue), certificate revoked"
        }

        return tab.rawValue
    }
}
