
import SwiftUI
import NimbleViews

struct AboutView: View {
    private let adminFacebookURL = URL(
        string: "https://www.facebook.com/share/158ggHBZxUa/?mibextid=wwXIfr"
    )!

    var body: some View {
        NBList(.localized("About")) {

            // Thông tin ứng dụng
            Section {
                HStack(spacing: 12) {
                    FRAppIconView(size: 54)

                    VStack(alignment: .leading, spacing: 4) {
                        Text("SignZ")
                            .font(.title2.weight(.bold))
                            .foregroundStyle(Color.accentColor)

                        HStack(spacing: 4) {
                            Text(.localized("Version"))
                            Text(Bundle.main.version)
                        }
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                    }

                    Spacer(minLength: 0)
                }
                .padding(.vertical, 5)
            }
            .listRowBackground(EmptyView())

            // Ghi công - nhấn để liên hệ Admin
            NBSection(.localized("Credits")) {
                Link(destination: adminFacebookURL) {
                    HStack(spacing: 14) {
                        Image("AdminAvatar")
                            .resizable()
                            .scaledToFill()
                            .frame(width: 58, height: 58)
                            .clipShape(Circle())
                            .overlay {
                                Circle().stroke(
                                    Color.primary.opacity(0.08),
                                    lineWidth: 1
                                )
                            }

                        VStack(alignment: .leading, spacing: 4) {
                            Text("Tunzg")
                                .font(.headline)
                                .foregroundStyle(.primary)

                            Text("Nhà phát triển")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)

                            Text("Liên hệ Admin · Facebook")
                                .font(.caption)
                                .foregroundStyle(Color.accentColor)
                        }

                        Spacer(minLength: 0)

                        Image(systemName: "arrow.up.right")
                            .font(.footnote.weight(.semibold))
                            .foregroundStyle(.tertiary)
                    }
                    .contentShape(Rectangle())
                    .padding(.vertical, 5)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(
                    "Tunzg, Nhà phát triển. Mở trang Facebook quản trị viên."
                )
            }
        }
    }
}
