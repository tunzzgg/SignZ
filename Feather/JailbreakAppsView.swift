import SwiftUI
import UIKit
import NimbleViews

/// Màn hình danh mục ứng dụng Jailbreak.
/// Chỉ giữ lại Dopamine; Unc0ver đã được gỡ khỏi màn hình này.
struct JailbreakAppsView: View {
    var body: some View {
        NBNavigationView("App JB") {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Ứng Dụng Jailbreak")
                            .font(.system(size: 21, weight: .bold))
                        Text("Chọn ứng dụng Jailbreak để xem phiên bản và tải xuống.")
                            .font(.system(size: 12))
                            .foregroundStyle(.secondary)
                    }

                    NavigationLink {
                        DopamineVersionsView()
                    } label: {
                        HStack(spacing: 10) {
                            DopamineAppIcon(size: 40, cornerRadius: 12)
                            VStack(alignment: .leading, spacing: 3) {
                                Text("Dopamine")
                                    .font(.system(size: 15, weight: .bold))
                                    .foregroundStyle(.primary)
                                Text("opa334 • Đang kiểm tra phiên bản mới nhất")
                                    .font(.system(size: 10))
                                    .foregroundStyle(.secondary)
                                Text("Xem phiên bản mới nhất và các bản cũ")
                                    .font(.system(size: 9))
                                    .foregroundStyle(.secondary)
                            }
                            Spacer(minLength: 2)
                            Image(systemName: "chevron.right")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundStyle(.tertiary)
                        }
                        .padding(10)
                        .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 14))
                        .contentShape(RoundedRectangle(cornerRadius: 14))
                    }
                    .buttonStyle(.plain)
                }
                .padding(14)
            }
            .background(Color(uiColor: .systemGroupedBackground))
        }
    }
}
