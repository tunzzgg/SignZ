import SwiftUI
import UIKit

/// Thanh điều hướng thu gọn thành một nút kính; chạm để mở các mục còn lại.
struct TabbarView: View {
    @State private var selectedTab: TabEnum = .sources
    @State private var isMenuExpanded = false
    @AppStorage("feather.selectedCert") private var selectedCertIndex: Int = 0

    @FetchRequest(
        entity: CertificatePair.entity(),
        sortDescriptors: [NSSortDescriptor(keyPath: \CertificatePair.date, ascending: false)],
        animation: .snappy
    )
    private var certificates: FetchedResults<CertificatePair>

    private let accentColor = Color(red: 0.12, green: 0.39, blue: 0.92)
    private let railWidth: CGFloat = 64

    var body: some View {
        HStack(spacing: 0) {
            TabEnum.view(for: selectedTab)
                .id(selectedTab)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color.clear)
                .transition(.opacity)
                .clipped()
                .animation(.easeInOut(duration: 0.22), value: selectedTab)

            tabDock
                .frame(width: railWidth)
                .frame(maxHeight: .infinity)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.clear)
        .ignoresSafeArea(.keyboard, edges: .bottom)
        .tint(accentColor)
    }

    private var tabDock: some View {
        VStack(spacing: 12) {
            SignZStatusIndicator()
                .padding(.top, 8)
            Spacer(minLength: 0)

            VStack(spacing: 9) {
                if isMenuExpanded {
                    VStack(spacing: 8) {
                        ForEach(TabEnum.defaultTabs, id: \.self) { tab in
                            menuTabButton(for: tab)
                        }
                    }
                    .padding(7)
                    .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 25, style: .continuous))
                    .overlay {
                        RoundedRectangle(cornerRadius: 25, style: .continuous)
                            .strokeBorder(Color.white.opacity(0.65), lineWidth: 0.8)
                    }
                    .shadow(color: .black.opacity(0.08), radius: 14, x: 0, y: 5)
                    .transition(.move(edge: .bottom).combined(with: .opacity).combined(with: .scale(scale: 0.92, anchor: .bottom)))
                }

                Button {
                    withAnimation(.spring(response: 0.34, dampingFraction: 0.78)) {
                        isMenuExpanded.toggle()
                    }
                } label: {
                    ZStack {
                        Circle()
                            .fill(.ultraThinMaterial)
                            .overlay(Circle().strokeBorder(Color.white.opacity(0.75), lineWidth: 0.8))
                            .shadow(color: accentColor.opacity(0.12), radius: 8, x: 0, y: 3)
                        Image(systemName: isMenuExpanded ? "xmark" : selectedTab.selectedIcon)
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundStyle(accentColor)
                    }
                    .frame(width: 48, height: 48)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(isMenuExpanded ? "Đóng menu điều hướng" : "Mở menu điều hướng")
            }
            .padding(.bottom, 28)
        }
        .frame(width: railWidth)
        .background(Color.clear)
    }

    private func menuTabButton(for tab: TabEnum) -> some View {
        let isSelected = selectedTab == tab
        return Button {
            withAnimation(.spring(response: 0.32, dampingFraction: 0.8)) {
                selectedTab = tab
                isMenuExpanded = false
            }
        } label: {
            Image(systemName: isSelected ? tab.selectedIcon : tab.icon)
                .font(.system(size: 17, weight: .semibold))
                .symbolRenderingMode(.hierarchical)
                .foregroundStyle(isSelected ? accentColor : Color.secondary)
                .frame(width: 43, height: 43)
                .background {
                    Circle()
                        .fill(isSelected ? accentColor.opacity(0.11) : Color.clear)
                }
                .overlay(alignment: .topTrailing) {
                    if tab == .certificates {
                        certificateDaysBadge.offset(x: 4, y: -4)
                    }
                }
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(tab.localizedTitle)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    @ViewBuilder
    private var certificateDaysBadge: some View {
        TimelineView(.periodic(from: .now, by: 60)) { context in
            if certificates.indices.contains(selectedCertIndex) {
                let certificate = certificates[selectedCertIndex]
                if certificate.revoked {
                    badgeView(text: "!", color: .red, accessibilityLabel: "Chứng chỉ đã bị thu hồi")
                } else if let expiration = certificate.expiration {
                    let today = Calendar.current.startOfDay(for: context.date)
                    let expirationDay = Calendar.current.startOfDay(for: expiration)
                    let daysLeft = max(0, Calendar.current.dateComponents([.day], from: today, to: expirationDay).day ?? 0)
                    let isExpired = expiration <= context.date
                    badgeView(
                        text: isExpired ? "!" : String(daysLeft),
                        color: isExpired ? .red : Color.expiration(days: daysLeft),
                        accessibilityLabel: isExpired ? "Chứng chỉ đã hết hạn" : "Chứng chỉ còn \(daysLeft) ngày"
                    )
                }
            }
        }
    }

    private func badgeView(text: String, color: Color, accessibilityLabel: String) -> some View {
        Text(text)
            .font(.system(size: 9, weight: .bold, design: .rounded))
            .monospacedDigit()
            .foregroundStyle(.white)
            .frame(minWidth: 17, minHeight: 17)
            .padding(.horizontal, 3)
            .background(color, in: Capsule())
            .overlay(Capsule().strokeBorder(Color.white.opacity(0.9), lineWidth: 1))
            .fixedSize()
            .accessibilityLabel(accessibilityLabel)
    }
}

private extension TabEnum {
    var localizedTitle: String {
        switch self {
        case .sources: return "Nguồn"
        case .library: return "Thư viện"
        case .jailbreak: return "App JB"
        case .certificates: return "Chứng chỉ"
        case .settings: return "Cài đặt"
        }
    }
}
