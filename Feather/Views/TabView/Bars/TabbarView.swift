import SwiftUI
import UIKit

/// Thanh điều hướng dạng rail dọc bên phải với các nút hiệu ứng kính mờ (glass)
/// và huy hiệu hiển thị số ngày còn lại của chứng chỉ đang chọn.
struct TabbarView: View {
    // MARK: - Trạng thái & dữ liệu

    @State private var selectedTab: TabEnum = .sources
    @AppStorage("feather.selectedCert") private var selectedCertIndex: Int = 0

    @FetchRequest(
        entity: CertificatePair.entity(),
        sortDescriptors: [NSSortDescriptor(keyPath: \CertificatePair.date, ascending: false)],
        animation: .snappy
    )
    private var certificates: FetchedResults<CertificatePair>

    // MARK: - Hằng số giao diện

    private let accentColor = Color(red: 0.12, green: 0.39, blue: 0.92)
    private let railWidth: CGFloat = 64
    private let secondsPerDay: TimeInterval = 86_400

    private var backgroundColor: Color {
        Color(uiColor: .systemGroupedBackground)
    }

    // MARK: - Thân giao diện

    var body: some View {
        ZStack {
            HStack(spacing: 0) {
                contentArea
                tabRail
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.clear)
        .ignoresSafeArea(.keyboard, edges: .bottom)
        .tint(accentColor)
    }

    // MARK: - Khu vực nội dung chính

    private var contentArea: some View {
        ZStack {
            Color.clear.ignoresSafeArea()

            // Giữ đúng một tab hiển thị ở thời điểm hiện tại để tránh khởi tạo thừa view.
            TabEnum.view(for: selectedTab)
                .id(selectedTab)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color.clear)
                .transition(.opacity)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.clear)
        .clipped()
        .animation(.easeInOut(duration: 0.22), value: selectedTab)
    }

    // MARK: - Cột nút điều hướng bên phải

    private var tabRail: some View {
        VStack(spacing: 12) {
            SignZStatusIndicator()
                .padding(.top, 8)

            Spacer(minLength: 0)

            ForEach(TabEnum.defaultTabs, id: \.self) { tab in
                glassTabButton(for: tab)
            }
        }
        .frame(width: railWidth)
        .frame(maxHeight: .infinity)
        .padding(.bottom, 28)
        .background(Color.clear)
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
                .foregroundStyle(isSelected ? accentColor : Color.secondary)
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
                            color: accentColor.opacity(isSelected ? 0.12 : 0.035),
                            radius: 7,
                            x: 0,
                            y: 3
                        )
                }
                .overlay(alignment: .topTrailing) {
                    if tab == .certificates {
                        certificateDaysBadge
                            .offset(x: 5, y: -5)
                    }
                }
                .scaleEffect(isSelected ? 1.03 : 1.0)
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .frame(width: 48, height: 48)
        .accessibilityLabel(tab.localizedTitle)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    // MARK: - Huy hiệu chứng chỉ

    @ViewBuilder
    private var certificateDaysBadge: some View {
        TimelineView(.periodic(from: .now, by: 60)) { context in
            if certificates.indices.contains(selectedCertIndex) {
                let certificate = certificates[selectedCertIndex]

                if certificate.revoked {
                    badgeView(
                        text: "!",
                        color: .red,
                        accessibilityLabel: "Chứng chỉ đã bị thu hồi"
                    )
                } else if let expiration = certificate.expiration {
                    // Use calendar days, matching the certificate row in Settings.
                    let today = Calendar.current.startOfDay(for: context.date)
                    let expirationDay = Calendar.current.startOfDay(for: expiration)
                    let daysLeft = max(0, Calendar.current.dateComponents([.day], from: today, to: expirationDay).day ?? 0)
                    let isExpired = expiration <= context.date
                    let badgeColor: Color = isExpired ? .red : Color.expiration(days: daysLeft)

                    badgeView(
                        text: isExpired ? "!" : "\(daysLeft)",
                        color: badgeColor,
                        accessibilityLabel: isExpired
                            ? "Chứng chỉ đã hết hạn"
                            : "Chứng chỉ còn \(daysLeft) ngày"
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
            .overlay {
                Capsule()
                    .strokeBorder(Color.white.opacity(0.9), lineWidth: 1)
            }
            .fixedSize()
            .accessibilityLabel(accessibilityLabel)
    }
}

// MARK: - Hỗ trợ tiếng Việt cho TabEnum

private extension TabEnum {
    var localizedTitle: String {
        switch self {
        case .sources:
            return "Nguồn"
        case .certificates:
            return "Chứng chỉ"
        default:
            return rawValue
        }
    }
}
