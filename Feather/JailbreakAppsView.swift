import SwiftUI
import UIKit
import NimbleViews

/// Màn hình App JB gồm hai cột: ứng dụng Jailbreak và gói tinh chỉnh.
struct JailbreakAppsView: View {
    @StateObject private var injectStore = InjectFileStore()
    @State private var isShowingInjectFiles = false

    private let accent = Color(red: 0.12, green: 0.39, blue: 0.92)

    var body: some View {
        NBNavigationView("App JB") {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    HStack(alignment: .center) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("App JB")
                                .font(.system(size: 23, weight: .bold))
                            Text("Ứng Dụng Jailbreak và gói tinh chỉnh")
                                .font(.system(size: 11))
                                .foregroundStyle(.secondary)
                        }
                        Spacer(minLength: 4)
                        Button {
                            isShowingInjectFiles = true
                        } label: {
                            VStack(spacing: 3) {
                                Image(systemName: "folder.fill")
                                    .font(.system(size: 17, weight: .semibold))
                                Text("File Tiêm")
                                    .font(.system(size: 9, weight: .semibold))
                            }
                            .foregroundStyle(accent)
                            .frame(minWidth: 52, minHeight: 48)
                            .background(accent.opacity(0.10), in: RoundedRectangle(cornerRadius: 13))
                        }
                        .buttonStyle(.plain)
                    }

                    HStack(alignment: .top, spacing: 10) {
                        // Cột trái: ứng dụng Jailbreak
                        VStack(alignment: .leading, spacing: 9) {
                            columnTitle("Ứng Dụng Jailbreak", count: 3)

                            NavigationLink {
                                Unc0verVersionsView()
                            } label: {
                                compactAppCard(
                                    icon: AnyView(Unc0verAppIcon(size: 36, cornerRadius: 11)),
                                    title: "unc0ver",
                                    subtitle: "Pwn20wnd",
                                    detail: "Phiên bản v8.1.0"
                                )
                            }
                            .buttonStyle(.plain)

                            NavigationLink {
                                DopamineVersionsView()
                            } label: {
                                compactAppCard(
                                    icon: AnyView(DopamineAppIcon(size: 36, cornerRadius: 11)),
                                    title: "Dopamine",
                                    subtitle: "opa334",
                                    detail: "Xem các phiên bản"
                                )
                            }
                            .buttonStyle(.plain)

                            NavigationLink {
                                ChimeraVersionsView()
                            } label: {
                                compactAppCard(
                                    icon: AnyView(ChimeraAppIcon(size: 36, cornerRadius: 11)),
                                    title: "Chimera",
                                    subtitle: "Electra Team",
                                    detail: "Phiên bản mới nhất 1.6.5"
                                )
                            }
                            .buttonStyle(.plain)
                        }
                        .frame(maxWidth: .infinity, alignment: .topLeading)

                        // Cột phải: gói tweak và công cụ tiêm
                        VStack(alignment: .leading, spacing: 9) {
                            columnTitle("Tweak/Deb/Dylib", count: injectStore.files.count)

                            Button {
                                isShowingInjectFiles = true
                            } label: {
                                VStack(alignment: .leading, spacing: 9) {
                                    Image(systemName: "shippingbox.fill")
                                        .font(.system(size: 25))
                                        .foregroundStyle(accent)
                                    Text("Tải gói tinh chỉnh")
                                        .font(.system(size: 13, weight: .bold))
                                        .foregroundStyle(.primary)
                                    Text("DEB • DYLIB • TWEAK • ZIP")
                                        .font(.system(size: 9, weight: .medium))
                                        .foregroundStyle(.secondary)
                                        .fixedSize(horizontal: false, vertical: true)
                                    Spacer(minLength: 0)
                                    Label("Mở File Tiêm", systemImage: "arrow.right")
                                        .font(.system(size: 10, weight: .semibold))
                                        .foregroundStyle(accent)
                                }
                                .frame(maxWidth: .infinity, minHeight: 128, alignment: .leading)
                                .padding(11)
                                .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16))
                                .overlay {
                                    RoundedRectangle(cornerRadius: 16)
                                        .strokeBorder(accent.opacity(0.08), lineWidth: 1)
                                }
                            }
                            .buttonStyle(.plain)

                            VStack(spacing: 5) {
                                Image(systemName: "folder")
                                    .font(.system(size: 20))
                                    .foregroundStyle(.secondary)
                                Text("\(injectStore.files.count) tệp đã lưu")
                                    .font(.system(size: 11, weight: .semibold))
                                    .foregroundStyle(.primary)
                                Text("Lưu riêng, không trộn với IPA")
                                    .font(.system(size: 9))
                                    .foregroundStyle(.secondary)
                                    .multilineTextAlignment(.center)
                            }
                            .frame(maxWidth: .infinity, minHeight: 75)
                            .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 15))
                        }
                        .frame(maxWidth: .infinity, alignment: .topLeading)
                    }
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 14)
            }
            .background(Color(uiColor: .systemGroupedBackground))
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        isShowingInjectFiles = true
                    } label: {
                        Image(systemName: "folder.badge.plus")
                    }
                    .accessibilityLabel("File Tiêm")
                }
            }
            .sheet(isPresented: $isShowingInjectFiles) {
                InjectFilesView(store: injectStore)
            }
            .onAppear {
                injectStore.reload()
            }
        }
    }

    private func columnTitle(_ title: String, count: Int) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(title)
                .font(.system(size: 12, weight: .bold))
                .lineLimit(2)
                .minimumScaleFactor(0.75)
            Text("\(count)")
                .font(.system(size: 10, weight: .semibold))
                .foregroundStyle(.secondary)
                .padding(.horizontal, 7)
                .padding(.vertical, 3)
                .background(Color.secondary.opacity(0.12), in: Capsule())
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.bottom, 2)
    }

    private func compactAppCard(icon: AnyView, title: String, subtitle: String, detail: String) -> some View {
        VStack(alignment: .leading, spacing: 7) {
            icon
            Text(title)
                .font(.system(size: 14, weight: .bold))
                .foregroundStyle(.primary)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
            Text(subtitle)
                .font(.system(size: 10))
                .foregroundStyle(.secondary)
                .lineLimit(1)
            Text(detail)
                .font(.system(size: 9))
                .foregroundStyle(.secondary)
                .lineLimit(2)
            Spacer(minLength: 0)
            HStack {
                Text("Xem phiên bản")
                    .font(.system(size: 9, weight: .semibold))
                    .foregroundStyle(accent)
                Spacer(minLength: 0)
                Image(systemName: "chevron.right")
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundStyle(.tertiary)
            }
        }
        .frame(maxWidth: .infinity, minHeight: 128, alignment: .leading)
        .padding(10)
        .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16))
        .contentShape(RoundedRectangle(cornerRadius: 16))
    }
}

/// Ảnh lấy từ Feather/Resources/Assets.xcassets/unc0ver.imageset/unc0ver.png.
private struct Unc0verAppIcon: View {
    var size: CGFloat
    var cornerRadius: CGFloat

    var body: some View {
        Image("unc0ver")
            .resizable()
            .scaledToFit()
            .frame(width: size, height: size)
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
            .accessibilityLabel("Biểu tượng unc0ver")
    }
}

/// Trang unc0ver: phiên bản mới nhất ở trên, danh sách phiên bản ở dưới.
struct Unc0verVersionsView: View {
    @State private var searchText = ""
    @State private var noticeMessage: String?
    @State private var isURLPromptPresented = false
    @State private var downloadURLString = ""

    private let accent = Color(red: 0.12, green: 0.39, blue: 0.92)
    private let latestIPA = URL(string: "https://unc0ver.dev/downloads/8.1.0/fc07a4f8b3417ef92ebe10440c2fa5a645d0453f/unc0ver_Release_8.1.0.ipa")!
    private let officialWebsite = URL(string: "https://unc0ver.dev/")!
    private let githubReleases = URL(string: "https://github.com/pwn20wndstuff/Undecimus/releases")!

    // Các URL IPA được khai báo trong danh mục ban đầu.
    private var verifiedDownloadURLs: [String: URL] {
        let links: [String: String] = [
            "8.1.0": "https://unc0ver.dev/downloads/8.1.0/fc07a4f8b3417ef92ebe10440c2fa5a645d0453f/unc0ver_Release_8.1.0.ipa",
            "8.0.2": "https://unc0ver.dev/downloads/8.0.2/9e44edfbfd1905cadf23c3b9ad1d5bed683ce061/unc0ver_Release_8.0.2.ipa",
            "8.0.1": "https://unc0ver.dev/downloads/8.0.1/076aeba87b437a6e3e13aaf62d256888929eb70c/unc0ver_Release_8.0.1.ipa",
            "8.0.0": "https://unc0ver.dev/downloads/8.0.0/83c16266696b792b0988e0e2d8908ab99b426fe6/unc0ver_Release_8.0.0.ipa",
            "7.0.2": "https://unc0ver.dev/downloads/7.0.2/11c3f7b0eea806ba3cac975f74dcc2cc4e916bac/unc0ver_Release_7.0.2.ipa",
            "7.0.1": "https://unc0ver.dev/downloads/7.0.1/4f30bccf1fe1d24f2764f0e78dc12c67bbd002d6/unc0ver_Release_7.0.1.ipa",
            "7.0.0": "https://unc0ver.dev/downloads/7.0.0/48073ecf35dcf43d0607ec779079e8a4d69e90c2/unc0ver_Release_7.0.0.ipa",
            "6.2.0": "https://unc0ver.dev/downloads/6.2.0/15e18e455ca3971433261443a42355ee883a2092/unc0ver_Release_6.2.0.ipa",
            "6.1.2": "https://unc0ver.dev/downloads/6.1.2/56dd2827d0f4585f6cf21a8e08a1a4eba6f2cdb2/unc0ver_Release_6.1.2.ipa",
            "6.1.1": "https://unc0ver.dev/downloads/6.1.1/decf7c36cc08118dc83ba455f8ca42e0e3cf354c/unc0ver_Release_6.1.1.ipa",
            "6.1.0": "https://unc0ver.dev/downloads/6.1.0/c6de3a4c9486f74c49dbfe01507f3cf27e4e1219/unc0ver_Release_6.1.0.ipa",
            "6.0.2": "https://unc0ver.dev/downloads/6.0.2/295da57f139b0b2e4151458ffc966477872d36dc/unc0ver_Release_6.0.2.ipa",
            "6.0.1": "https://unc0ver.dev/downloads/6.0.1/3cf530404edc45a752b1e7a1674024a1430ec0af/unc0ver_Release_6.0.1.ipa",
            "6.0.0": "https://unc0ver.dev/downloads/6.0.0/dcf988f66cca8c732decf4d4e4b44eb4fc52582a/unc0ver_6.0.0.ipa",
            "5.3.1": "https://unc0ver.dev/downloads/5.3.1/72004596b31ba3eae886ac6cc781725879d3b7a4/unc0ver_5.3.1.ipa",
            "5.3.0": "https://unc0ver.dev/downloads/5.3.0/3253a9b4c0de990a9a06793117e5958f7164c2f4/unc0ver_5.3.0.ipa",
            "5.2.1": "https://unc0ver.dev/downloads/5.2.1/unc0ver_5.2.1.ipa",
            "5.2.0": "https://github.com/pwn20wndstuff/Undecimus/releases/download/v5.2.0/unc0ver_5.2.0.ipa",
            "5.0.1": "https://github.com/pwn20wndstuff/Undecimus/releases/download/v5.0.1/unc0ver-v5.0.1.ipa",
            "5.0.0": "https://github.com/pwn20wndstuff/Undecimus/releases/download/v5.0.0/unc0ver-v5.0.0.ipa",
            "4.3.1": "https://github.com/pwn20wndstuff/Undecimus/releases/download/v4.3.1/Undecimus-v4.3.1.ipa",
            "4.2.1": "https://github.com/pwn20wndstuff/Undecimus/releases/download/v4.2.1/Undecimus-v4.2.1.ipa",
            "4.2.0": "https://github.com/pwn20wndstuff/Undecimus/releases/download/v4.2.0/Undecimus-v4.2.0.ipa",
            "4.1.1": "https://github.com/pwn20wndstuff/Undecimus/releases/download/v4.1.1/Undecimus-v4.1.1.ipa",
            "4.1.0": "https://github.com/pwn20wndstuff/Undecimus/releases/download/v4.1.0/Undecimus-v4.1.0.ipa",
            "4.0.3": "https://github.com/pwn20wndstuff/Undecimus/releases/download/v4.0.3/Undecimus-v4.0.3.ipa",
            "4.0.2": "https://github.com/pwn20wndstuff/Undecimus/releases/download/v4.0.2/Undecimus-v4.0.2.ipa",
            "4.0.1": "https://github.com/pwn20wndstuff/Undecimus/releases/download/v4.0.1/Undecimus-v4.0.1.ipa",
            "4.0.0": "https://github.com/pwn20wndstuff/Undecimus/releases/download/v4.0.0/Undecimus-v4.0.0.ipa",
            "3.8.0~b1": "https://github.com/pwn20wndstuff/Undecimus/releases/download/v3.8.0%25b1/Undecimus-v3.8.0.b1.ipa",
            "3.7.0~b4": "https://github.com/pwn20wndstuff/Undecimus/releases/download/v3.7.0%25b4/Undecimus-v3.7.0.b1.ipa",
            "3.6.3": "https://github.com/pwn20wndstuff/Undecimus/releases/download/v3.6.3/Undecimus-v3.6.3.ipa",
            "3.6.2": "https://github.com/pwn20wndstuff/Undecimus/releases/download/v3.6.2/Undecimus-v3.6.2.ipa",
            "3.6.0": "https://github.com/pwn20wndstuff/Undecimus/releases/download/v3.6.0/Undecimus-v3.6.0.ipa",
            "3.5.6": "https://github.com/pwn20wndstuff/Undecimus/releases/download/v3.5.6/Undecimus-v3.5.6.ipa",
            "3.5.5": "https://github.com/pwn20wndstuff/Undecimus/releases/download/v3.5.5/Undecimus-v3.5.5.ipa",
            "3.5.2": "https://github.com/pwn20wndstuff/Undecimus/releases/download/v3.5.2/Undecimus-v3.5.2.ipa",
            "3.5.1": "https://github.com/pwn20wndstuff/Undecimus/releases/download/v3.5.1/Undecimus-v3.5.1.ipa",
            "3.5.0": "https://github.com/pwn20wndstuff/Undecimus/releases/download/v3.5.0/Undecimus-v3.5.0.ipa",
            "3.4.2": "https://github.com/pwn20wndstuff/Undecimus/releases/download/v3.4.2/Undecimus-v3.4.2.ipa",
            "3.4.1": "https://github.com/pwn20wndstuff/Undecimus/releases/download/v3.4.1/Undecimus-v3.4.1.ipa",
            "3.4.0": "https://github.com/pwn20wndstuff/Undecimus/releases/download/v3.4.0/Undecimus-v3.4.0.ipa",
            "3.3.8": "https://github.com/pwn20wndstuff/Undecimus/releases/download/v3.3.8/Undecimus-v3.3.8.ipa",
            "3.3.7": "https://github.com/pwn20wndstuff/Undecimus/releases/download/v3.3.7/Undecimus-v3.3.7.ipa",
            "3.3.6": "https://github.com/pwn20wndstuff/Undecimus/releases/download/v3.3.6/Undecimus-v3.3.6.ipa",
            "3.3.5": "https://github.com/pwn20wndstuff/Undecimus/releases/download/v3.3.5/Undecimus-v3.3.5.ipa"
        ]
        return links.compactMapValues(URL.init(string:))
    }

    private let versions: [String] = [
        "8.1.0", "8.0.2", "8.0.1", "8.0.0", "7.0.2", "7.0.1", "7.0.0",
        "6.2.0", "6.1.2", "6.1.1", "6.1.0", "6.0.2", "6.0.1", "6.0.0",
        "5.3.1", "5.3.0", "5.2.1", "5.2.0", "5.0.1", "5.0.0",
        "4.3.1", "4.2.1", "4.2.0", "4.1.1", "4.1.0", "4.0.3", "4.0.2", "4.0.1", "4.0.0",
        "3.8.0~b1", "3.7.0~b4", "3.6.3", "3.6.2+1.gb9c17cb", "3.6.2", "3.6.1", "3.6.0",
        "3.5.6", "3.5.5", "3.5.2", "3.5.1", "3.5.0", "3.4.2", "3.4.1", "3.4.0",
        "3.3.8", "3.3.7", "3.3.6", "3.3.5", "3.3.4", "3.3.3", "3.3.2", "3.3.1", "3.3.0",
        "3.2.1", "3.2.0", "3.1.3", "3.1.2", "3.1.1", "3.1.0", "3.0.1", "3.0.0",
        "2.2.6", "2.2.5", "2.2.2", "2.2.1", "2.2.0", "2.1.4", "2.1.3+1.g8f6fd5b",
        "2.1.1", "2.1.0", "2.0.2", "2.0.1", "2.0.0",
        "1.1.4", "1.1.3", "1.1.2", "1.1.1", "1.1.0", "1.0.3", "1.0.2", "1.0.1", "1.0.0",
        "RC9", "RC8", "RC7", "RC6", "RC5", "RC4", "RC3", "RC2", "RC1"
    ]

    private var filteredVersions: [String] {
        searchText.isEmpty ? versions : versions.filter { $0.localizedCaseInsensitiveContains(searchText) }
    }

    var body: some View {
        NBNavigationView("unc0ver") {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("unc0ver")
                            .font(.system(size: 23, weight: .bold))
                        Text("Tải phiên bản mới nhất hoặc tìm trong danh sách phiên bản cũ.")
                            .font(.system(size: 13))
                            .foregroundStyle(.secondary)
                    }

                    latestCard

                    HStack {
                        Label("Danh sách phiên bản unc0ver", systemImage: "clock.arrow.circlepath")
                            .font(.system(size: 16, weight: .semibold))
                        Spacer()
                        Text("\(versions.count) bản")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(.secondary)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 5)
                            .background(Color.secondary.opacity(0.12), in: Capsule())
                    }

                    searchField
                    LazyVStack(spacing: 8) {
                        ForEach(filteredVersions, id: \.self) { version in
                            versionRow(version)
                        }
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Các phiên bản đời đầu")
                            .font(.system(size: 15, weight: .semibold))
                        Text("unc0ver từng có các bản thử nghiệm RC từ năm 2018, tiếp theo là các phiên bản 1.x. Với những bản chưa có liên kết IPA trực tiếp được xác minh, SignZ sẽ mở trang phát hành để bạn kiểm tra.")
                            .font(.system(size: 12))
                            .foregroundStyle(.secondary)
                        Button {
                            UIApplication.shared.open(githubReleases)
                        } label: {
                            Label("Xem các bản phát hành trên GitHub", systemImage: "arrow.up.right.square")
                                .font(.system(size: 13, weight: .semibold))
                        }
                        .buttonStyle(.plain)
                        .foregroundStyle(accent)
                    }
                    .padding(14)
                    .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16))

                    Text("Các liên kết IPA trực tiếp sẽ được tải bằng trình tải tích hợp và chuyển vào Thư viện > Nhập File. Nếu phiên bản chưa có liên kết IPA được xác minh, SignZ sẽ mở trang GitHub đã lọc theo phiên bản đó để bạn kiểm tra tệp tải xuống.")
                        .font(.system(size: 12))
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(16)
            }
            .background(Color(uiColor: .systemGroupedBackground))
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Menu {
                        Button("Tải từ liên kết URL", systemImage: "globe") {
                            isURLPromptPresented = true
                        }
                        Button("Trang chính thức unc0ver", systemImage: "safari") {
                            UIApplication.shared.open(officialWebsite)
                        }
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .alert("Tải ứng dụng JB từ URL", isPresented: $isURLPromptPresented) {
                TextField("https://example.com/app.ipa", text: $downloadURLString)
                    .textInputAutocapitalization(.never)
                    .keyboardType(.URL)
                    .autocorrectionDisabled()
                Button("Hủy", role: .cancel) { downloadURLString = "" }
                Button("Tải xuống") { startCustomDownload() }
            } message: {
                Text("Dán đường dẫn tải trực tiếp đến tệp .ipa hoặc .tipa.")
            }
            .alert("Thông báo", isPresented: Binding(
                get: { noticeMessage != nil },
                set: { if !$0 { noticeMessage = nil } }
            )) {
                Button("Đóng", role: .cancel) { noticeMessage = nil }
            } message: {
                Text(noticeMessage ?? "")
            }
        }
    }

    private var latestCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                Unc0verAppIcon(size: 50, cornerRadius: 14)
                VStack(alignment: .leading, spacing: 3) {
                    Text("unc0ver")
                        .font(.system(size: 18, weight: .bold))
                    Text("Pwn20wnd • v8.1.0")
                        .font(.system(size: 12))
                        .foregroundStyle(.secondary)
                    Text("iOS 11.0–14.8 • IPA")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Text("Mới nhất")
                    .font(.system(size: 9, weight: .bold))
                    .foregroundStyle(accent)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 5)
                    .background(accent.opacity(0.10), in: Capsule())
            }

            Button(action: downloadLatest) {
                Label("Tải unc0ver v8.1.0", systemImage: "arrow.down.circle.fill")
                    .font(.system(size: 14, weight: .semibold))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 13)
                    .background(accent.opacity(0.12), in: RoundedRectangle(cornerRadius: 13))
            }
            .buttonStyle(.plain)
            .foregroundStyle(accent)

            Button {
                UIApplication.shared.open(officialWebsite)
            } label: {
                Text("Trang chính thức")
                    .font(.system(size: 11, weight: .medium))
            }
            .buttonStyle(.plain)
            .foregroundStyle(accent)

            Text("unc0ver chỉ tương thích với một số phiên bản iOS và thiết bị nhất định. Hãy kiểm tra khả năng tương thích trước khi tải và sử dụng.")
                .font(.system(size: 11))
                .foregroundStyle(.secondary)
        }
        .padding(15)
        .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 20))
    }

    private var searchField: some View {
        HStack(spacing: 9) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(.secondary)
            TextField("Tìm phiên bản unc0ver...", text: $searchText)
                .font(.system(size: 14))
                .autocorrectionDisabled()
                .textInputAutocapitalization(.never)
        }
        .padding(.horizontal, 13)
        .padding(.vertical, 11)
        .background(Color(uiColor: .tertiarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 12))
    }

    private func versionRow(_ version: String) -> some View {
        HStack(spacing: 11) {
            Unc0verAppIcon(size: 38, cornerRadius: 11)
            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 6) {
                    Text("unc0ver v\(version)")
                        .font(.system(size: 14, weight: .semibold))
                    if version == "8.1.0" {
                        Text("Mới nhất")
                            .font(.system(size: 9, weight: .bold))
                            .foregroundStyle(accent)
                    }
                }
                Text(version == "8.1.0" ? "Hỗ trợ iOS 12.5.6–12.5.8" : "Bản phát hành lịch sử")
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)
            }
            Spacer(minLength: 4)
            Button {
                downloadVersion(version)
            } label: {
                Image(systemName: "arrow.down.circle.fill")
                    .font(.system(size: 23))
                    .foregroundStyle(accent)
                    .frame(width: 34, height: 38)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Tải phiên bản \(version)")
        }
        .padding(.horizontal, 11)
        .padding(.vertical, 8)
        .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 14))
    }

    private func downloadLatest() {
        startOfficialDownload(latestIPA, version: "8.1.0")
    }

    private func downloadVersion(_ version: String) {
        guard let url = verifiedDownloadURLs[version] else {
            var components = URLComponents(url: githubReleases, resolvingAgainstBaseURL: false)
            components?.queryItems = [URLQueryItem(name: "q", value: version)]
            UIApplication.shared.open(components?.url ?? githubReleases)
            noticeMessage = "Đã mở trang phát hành unc0ver v\(version). Nếu GitHub còn lưu tệp IPA của phiên bản này, hãy chọn đúng tệp để tải. Một số bản thử nghiệm rất cũ có thể không còn tệp IPA công khai."
            return
        }
        startOfficialDownload(url, version: version)
    }

    private func startOfficialDownload(_ url: URL, version: String) {
        _ = DownloadManager.shared.startDownload(
            from: url,
            id: "SignZ_unc0ver_\(version)_\(UUID().uuidString)"
        )
        noticeMessage = "Đã gửi yêu cầu tải unc0ver v\(version) đến trình tải tích hợp. Kiểm tra Thư viện > Nhập File sau khi tải và xử lý hoàn tất."
    }

    private func startCustomDownload() {
        let raw = downloadURLString.trimmingCharacters(in: .whitespacesAndNewlines)
        downloadURLString = ""

        guard
            let url = URL(string: raw),
            let scheme = url.scheme?.lowercased(),
            ["https", "http"].contains(scheme),
            ["ipa", "tipa"].contains(url.pathExtension.lowercased())
        else {
            noticeMessage = "Đường dẫn không hợp lệ. Vui lòng nhập liên kết trực tiếp kết thúc bằng .ipa hoặc .tipa."
            return
        }

        _ = DownloadManager.shared.startDownload(
            from: url,
            id: "SignZ_JB_\(UUID().uuidString)"
        )
        noticeMessage = "Đã gửi yêu cầu tải đến trình tải tích hợp. Kiểm tra Thư viện > Nhập File sau khi tải xong."
    }
}


// MARK: - Kho lưu trữ riêng cho Tweak / DEB / DYLIB

@MainActor
final class InjectFileStore: ObservableObject {
    @Published private(set) var files: [URL] = []
    @Published var isDownloading = false
    @Published var statusMessage: String?

    private let allowedExtensions: Set<String> = ["deb", "dylib", "tweak", "zip", "plist"]

    private var folderURL: URL {
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        return base.appendingPathComponent("SignZ/InjectFiles", isDirectory: true)
    }

    func reload() {
        do {
            try FileManager.default.createDirectory(at: folderURL, withIntermediateDirectories: true)
            files = try FileManager.default.contentsOfDirectory(
                at: folderURL,
                includingPropertiesForKeys: [.fileSizeKey, .contentModificationDateKey],
                options: [.skipsHiddenFiles]
            ).filter { allowedExtensions.contains($0.pathExtension.lowercased()) }
             .sorted { $0.lastPathComponent.localizedCaseInsensitiveCompare($1.lastPathComponent) == .orderedAscending }
        } catch {
            statusMessage = "Không thể đọc thư mục File Tiêm: \\(error.localizedDescription)"
        }
    }

    func download(from url: URL) async {
        let ext = url.pathExtension.lowercased()
        guard allowedExtensions.contains(ext) else {
            statusMessage = "Chỉ hỗ trợ tệp .deb, .dylib, .tweak, .zip hoặc .plist."
            return
        }

        isDownloading = true
        defer { isDownloading = false }

        do {
            let (temporaryURL, response) = try await URLSession.shared.download(from: url)
            let suggestedName = response.suggestedFilename ?? url.lastPathComponent
            let safeName = suggestedName.replacingOccurrences(of: "/", with: "_")
            let destination = folderURL.appendingPathComponent(safeName.isEmpty ? "InjectFile.\\(ext)" : safeName)

            try FileManager.default.createDirectory(at: folderURL, withIntermediateDirectories: true)
            if FileManager.default.fileExists(atPath: destination.path) {
                try FileManager.default.removeItem(at: destination)
            }
            try FileManager.default.moveItem(at: temporaryURL, to: destination)
            reload()
            statusMessage = "Đã lưu \\(destination.lastPathComponent) vào File Tiêm."
        } catch {
            statusMessage = "Tải tệp thất bại: \\(error.localizedDescription)"
        }
    }

    func delete(_ url: URL) {
        do {
            try FileManager.default.removeItem(at: url)
            reload()
        } catch {
            statusMessage = "Không thể xóa tệp: \\(error.localizedDescription)"
        }
    }
}

/// Danh sách các gói đã tải, độc lập với Thư viện IPA.
struct InjectFilesView: View {
    @ObservedObject var store: InjectFileStore
    @Environment(\.dismiss) private var dismiss
    @State private var isURLPromptPresented = false
    @State private var urlString = ""
    @State private var fileToDelete: URL?

    private let accent = Color(red: 0.12, green: 0.39, blue: 0.92)

    var body: some View {
        NavigationView {
            List {
                Section {
                    if store.files.isEmpty {
                        VStack(spacing: 10) {
                            Image(systemName: "shippingbox")
                                .font(.system(size: 30))
                                .foregroundStyle(.secondary)
                            Text("Chưa Có File Tiêm")
                                .font(.system(size: 15, weight: .semibold))
                            Text("Tải tệp DEB, DYLIB, TWEAK hoặc ZIP bằng nút + ở góc trên.")
                                .font(.system(size: 12))
                                .foregroundStyle(.secondary)
                                .multilineTextAlignment(.center)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 28)
                        .listRowBackground(Color.clear)
                    } else {
                        ForEach(store.files, id: \.path) { file in
                            HStack(spacing: 11) {
                                Image(systemName: iconName(for: file))
                                    .font(.system(size: 21))
                                    .foregroundStyle(accent)
                                    .frame(width: 34, height: 38)
                                VStack(alignment: .leading, spacing: 3) {
                                    Text(file.lastPathComponent)
                                        .font(.system(size: 13, weight: .semibold))
                                        .lineLimit(2)
                                    Text(file.pathExtension.uppercased() + " • " + fileSize(file))
                                        .font(.system(size: 10))
                                        .foregroundStyle(.secondary)
                                }
                                Spacer(minLength: 4)
                                Button(role: .destructive) {
                                    fileToDelete = file
                                } label: {
                                    Image(systemName: "trash")
                                        .font(.system(size: 14))
                                }
                                .buttonStyle(.borderless)
                            }
                            .padding(.vertical, 3)
                        }
                    }
                } header: {
                    Text("Tệp đã tải (\\(store.files.count))")
                } footer: {
                    Text("Các tệp được lưu trong vùng dữ liệu riêng của SignZ, không xuất hiện trong Thư viện IPA.")
                }
            }
            .listStyle(.insetGrouped)
            .navigationTitle("File Tiêm")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Đóng") { dismiss() }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        isURLPromptPresented = true
                    } label: {
                        Image(systemName: "plus")
                    }
                    .accessibilityLabel("Tải tệp từ URL")
                }
            }
            .onAppear { store.reload() }
            .alert("Tải Tweak / Deb / Dylib", isPresented: $isURLPromptPresented) {
                TextField("https://example.com/package.deb", text: $urlString)
                    .keyboardType(.URL)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                Button("Hủy", role: .cancel) { urlString = "" }
                Button("Tải xuống") {
                    let raw = urlString.trimmingCharacters(in: .whitespacesAndNewlines)
                    urlString = ""
                    guard let url = URL(string: raw),
                          ["https", "http"].contains(url.scheme?.lowercased() ?? "") else {
                        store.statusMessage = "URL không hợp lệ."
                        return
                    }
                    Task { await store.download(from: url) }
                }
            } message: {
                Text("Dán liên kết tải trực tiếp kết thúc bằng .deb, .dylib, .tweak, .zip hoặc .plist.")
            }
            .alert("Thông báo", isPresented: Binding(
                get: { store.statusMessage != nil },
                set: { if !$0 { store.statusMessage = nil } }
            )) {
                Button("Đóng", role: .cancel) { store.statusMessage = nil }
            } message: {
                Text(store.statusMessage ?? "")
            }
            .confirmationDialog(
                "Xóa tệp này khỏi File Tiêm?",
                isPresented: Binding(
                    get: { fileToDelete != nil },
                    set: { if !$0 { fileToDelete = nil } }
                ),
                titleVisibility: .visible
            ) {
                Button("Xóa", role: .destructive) {
                    if let file = fileToDelete { store.delete(file) }
                    fileToDelete = nil
                }
                Button("Hủy", role: .cancel) { fileToDelete = nil }
            }
        }
    }

    private func iconName(for file: URL) -> String {
        switch file.pathExtension.lowercased() {
        case "deb": return "shippingbox.fill"
        case "dylib", "tweak": return "puzzlepiece.extension.fill"
        case "zip": return "doc.zipper"
        default: return "doc.text"
        }
    }

    private func fileSize(_ url: URL) -> String {
        let bytes = (try? url.resourceValues(forKeys: [.fileSizeKey]).fileSize) ?? 0
        if bytes >= 1_000_000 { return String(format: "%.1f MB", Double(bytes) / 1_000_000) }
        return String(format: "%.0f KB", Double(bytes) / 1_000)
    }
}
