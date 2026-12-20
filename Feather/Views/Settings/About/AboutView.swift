
import SwiftUI
import NimbleViews

struct AboutView: View {
    private let adminFacebookURL = URL(
        string: "https://www.facebook.com/share/158ggHBZxUa/?mibextid=wwXIfr"
    )!

    var body: some View {
        NBList(.localized("About")) {

            // Thông tin SignZ - bố cục gọn bên trái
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

            // Ghi công
            NBSection(.localized("Credits")) {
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

                        Text("Nhà phát triển")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }

                    Spacer(minLength: 0)
                }
                .padding(.vertical, 5)
            }

            // Liên hệ Admin
            NBSection("Liên Hệ Admin") {
                Link(destination: adminFacebookURL) {
                    HStack(spacing: 12) {
                        Image(systemName: "link")
                            .font(.system(size: 27))
                            .foregroundStyle(Color.accentColor)
                            .frame(width: 42)

                        VStack(alignment: .leading, spacing: 3) {
                            Text("Facebook")
                                .font(.headline)
                                .foregroundStyle(.primary)

                            Text("Liên hệ quản trị viên SignZ")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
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
            }
        }
    }
}
