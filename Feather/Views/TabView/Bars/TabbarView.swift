import SwiftUI
import UIKit
import UniformTypeIdentifiers

/// Thanh điều hướng thu gọn: chỉ hiển thị tab hiện tại.
/// Khi nhấn, các tab còn lại bung ra theo chiều dọc với hiệu ứng spring.
struct TabbarView: View {
    @State private var selectedTab: SignZRailTab = .existing(.sources)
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
            contentArea
            tabRail
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.clear)
        .ignoresSafeArea(.keyboard, edges: .bottom)
        .tint(accentColor)
    }

    private var contentArea: some View {
        ZStack {
            Color.clear.ignoresSafeArea()
            selectedTabContent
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

    private var tabRail: some View {
        VStack(spacing: 12) {
            SignZStatusIndicator()
                .padding(.top, 8)

            Spacer(minLength: 0)

            VStack(spacing: 10) {
                if isMenuExpanded {
                    ForEach(SignZRailTab.allTabs.filter { $0 != selectedTab }, id: \.self) { tab in
                        tabButton(for: tab)
                            .transition(
                                .asymmetric(
                                    insertion: .scale(scale: 0.45, anchor: .bottom).combined(with: .opacity).combined(with: .move(edge: .bottom)),
                                    removal: .scale(scale: 0.45, anchor: .bottom).combined(with: .opacity).combined(with: .move(edge: .bottom))
                                )
                            )
                    }
                }

                // Nút duy nhất khi thu gọn; khi bung ra, đây là nút đóng menu.
                Button {
                    withAnimation(.spring(response: 0.42, dampingFraction: 0.76)) {
                        isMenuExpanded.toggle()
                    }
                } label: {
                    Image(systemName: isMenuExpanded ? "xmark" : selectedTab.selectedIcon)
                        .font(.system(size: isMenuExpanded ? 17 : 19, weight: .semibold))
                        .symbolRenderingMode(.hierarchical)
                        .foregroundStyle(isMenuExpanded ? Color.secondary : accentColor)
                        .frame(width: 48, height: 48)
                        .background(glassCircle(isSelected: !isMenuExpanded))
                        .overlay(alignment: .topTrailing) {
                            if !isMenuExpanded && selectedTab == .existing(.certificates) {
                                certificateDaysBadge.offset(x: 5, y: -5)
                            }
                        }
                        .contentShape(Circle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(isMenuExpanded ? "Đóng thanh điều hướng" : "Mở thanh điều hướng")
                .accessibilityHint("Hiển thị hoặc thu gọn các mục điều hướng")
            }
            .frame(maxWidth: .infinity)
            .animation(.spring(response: 0.42, dampingFraction: 0.76), value: isMenuExpanded)

        }
        .frame(width: railWidth)
        .frame(maxHeight: .infinity)
        .padding(.bottom, 28)
        .background(Color.clear)
    }

    @ViewBuilder
    private var selectedTabContent: some View {
        switch selectedTab {
        case .existing(let tab):
            TabEnum.view(for: tab)
        case .injection:
            TabbarInjectionFilesView()
        }
    }

    private func tabButton(for tab: SignZRailTab) -> some View {
        Button {
            withAnimation(.spring(response: 0.38, dampingFraction: 0.78)) {
                selectedTab = tab
                isMenuExpanded = false
            }
        } label: {
            Image(systemName: tab.icon)
                .font(.system(size: 18, weight: .semibold))
                .symbolRenderingMode(.hierarchical)
                .foregroundStyle(Color.secondary)
                .frame(width: 44, height: 44)
                .background(glassCircle(isSelected: false))
                .overlay(alignment: .topTrailing) {
                    if tab == .existing(.certificates) {
                        certificateDaysBadge.offset(x: 5, y: -5)
                    }
                }
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .frame(width: 48, height: 48)
        .accessibilityLabel(tab.localizedTitle)
    }

    private func glassCircle(isSelected: Bool) -> some View {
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
                    let badgeColor: Color = isExpired ? .red : Color.expiration(days: daysLeft)

                    badgeView(
                        text: isExpired ? "!" : "\(daysLeft)",
                        color: badgeColor,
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
            .overlay { Capsule().strokeBorder(Color.white.opacity(0.9), lineWidth: 1) }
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
        case .settings: return "Cài đặt"
        case .certificates: return "Chứng chỉ"
        }
    }
}

/// Giữ nguyên TabEnum hiện có và thêm một mục vào thanh điều hướng.
private enum SignZRailTab: Hashable {
    case existing(TabEnum)
    case injection

    static var allTabs: [Self] {
        var tabs: [Self] = []
        for tab in TabEnum.defaultTabs {
            tabs.append(.existing(tab))
            if tab == .jailbreak {
                tabs.append(.injection)
            }
        }
        return tabs
    }

    var icon: String {
        switch self {
        case .existing(let tab): return tab.icon
        case .injection: return "folder"
        }
    }

    var selectedIcon: String {
        switch self {
        case .existing(let tab): return tab.selectedIcon
        case .injection: return "folder.fill"
        }
    }

    var localizedTitle: String {
        switch self {
        case .existing(let tab): return tab.localizedTitle
        case .injection: return "File Tiêm"
        }
    }
}

private struct TabbarInjectionFilesView: View {
    @State private var files: [URL] = []
    @State private var importing = false
    @State private var errorMessage: String?

    private let fileManager = FileManager.default
    private let extensions = ["deb", "dylib", "zip", "tweak"]

    private var directory: URL {
        fileManager.urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("SignZInjectionFiles", isDirectory: true)
    }

    private var allowedTypes: [UTType] {
        [.zip] + extensions.compactMap { UTType(filenameExtension: $0) }
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Button {
                        importing = true
                    } label: {
                        Label("Nhập file tiêm", systemImage: "folder.badge.plus")
                    }
                    Text("Hỗ trợ DEB, DYLIB, TWEAK và ZIP.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }

                Section("Tệp đã lưu (\(files.count))") {
                    if files.isEmpty {
                        Text("Chưa có tệp nào.")
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach(files, id: \.self) { file in
                            Label(file.lastPathComponent, systemImage: "doc.zipper")
                                .lineLimit(2)
                        }
                        .onDelete(perform: deleteFiles)
                    }
                }
            }
            .navigationTitle("File Tiêm")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        importing = true
                    } label: {
                        Image(systemName: "plus")
                    }
                    .accessibilityLabel("Nhập file tiêm")
                }
                if !files.isEmpty {
                    ToolbarItem(placement: .navigationBarLeading) {
                        EditButton()
                    }
                }
            }
            .fileImporter(
                isPresented: $importing,
                allowedContentTypes: allowedTypes,
                allowsMultipleSelection: true
            ) { result in
                switch result {
                case .success(let urls):
                    importFiles(urls)
                case .failure(let error):
                    errorMessage = error.localizedDescription
                }
            }
            .alert("Thông báo", isPresented: Binding(
                get: { errorMessage != nil },
                set: { if !$0 { errorMessage = nil } }
            )) {
                Button("Đóng", role: .cancel) { errorMessage = nil }
            } message: {
                Text(errorMessage ?? "")
            }
            .onAppear(perform: reloadFiles)
        }
    }

    private func reloadFiles() {
        do {
            try fileManager.createDirectory(at: directory, withIntermediateDirectories: true)
            files = try fileManager.contentsOfDirectory(
                at: directory,
                includingPropertiesForKeys: [.isRegularFileKey],
                options: [.skipsHiddenFiles]
            )
            .filter { (try? $0.resourceValues(forKeys: [.isRegularFileKey]).isRegularFile) == true }
            .sorted { $0.lastPathComponent.localizedStandardCompare($1.lastPathComponent) == .orderedAscending }
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func importFiles(_ urls: [URL]) {
        var failures: [String] = []
        for url in urls {
            let scoped = url.startAccessingSecurityScopedResource()
            defer { if scoped { url.stopAccessingSecurityScopedResource() } }
            guard extensions.contains(url.pathExtension.lowercased()) else {
                failures.append("\(url.lastPathComponent): định dạng không được hỗ trợ.")
                continue
            }
            do {
                try fileManager.createDirectory(at: directory, withIntermediateDirectories: true)
                var destination = directory.appendingPathComponent(url.lastPathComponent)
                if fileManager.fileExists(atPath: destination.path) {
                    let name = url.deletingPathExtension().lastPathComponent
                    destination = directory.appendingPathComponent("\(name)-\(UUID().uuidString)")
                        .appendingPathExtension(url.pathExtension)
                }
                try fileManager.copyItem(at: url, to: destination)
            } catch {
                failures.append("\(url.lastPathComponent): \(error.localizedDescription)")
            }
        }
        reloadFiles()
        if !failures.isEmpty { errorMessage = failures.joined(separator: "\n") }
    }

    private func deleteFiles(at offsets: IndexSet) {
        for index in offsets {
            do {
                try fileManager.removeItem(at: files[index])
            } catch {
                errorMessage = error.localizedDescription
            }
        }
        reloadFiles()
    }
}

