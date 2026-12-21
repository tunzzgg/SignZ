//
//  SourcesView.swift
//  SignZ
//
//  Two-column Sources screen. Compact default repository cards with
//  add/remove (+ / x) and repository information (!) actions.
//

import CoreData
import AltSourceKit
import SwiftUI
import NimbleViews
import NimbleJSON
import OSLog

struct SourcesView: View {
    @StateObject private var viewModel = SourcesViewModel.shared
    @State private var isAddingPresented = false
    @State private var searchText = ""
    @State private var recommendedSources: [(url: URL, data: ASRepository)] = []
    @State private var isLoadingRecommended = false
    @State private var selectedRepositoryInfo: RepositoryInfoItem?

    private let dataService = NBFetchService()

    private let recommendedSourceURLs: [URL] = [
        "https://raw.githubusercontent.com/claration/Feather/refs/heads/main/app-repo.json",
        "https://raw.githubusercontent.com/Aidoku/Aidoku/altstore/apps.json",
        "https://github.com/chachillie/Flycast-iOS/raw/main/flycast-ios.json",
        "https://xitrix.github.io/iTorrent/AltStore.json",
        "https://altstore.oatmealdome.me/",
        "https://raw.githubusercontent.com/LiveContainer/LiveContainer/refs/heads/main/apps.json",
        "https://pokemmo.com/altstore",
        "https://provenance-emu.com/apps.json",
        "https://community-apps.sidestore.io/sidecommunity.json",
        "https://alt.getutm.app",
        "https://raw.githubusercontent.com/paigely/Navic/refs/heads/master/app-repo.json",
        "https://stikdebug.xyz/index.json",
        "https://apps.manicemu.site/altstore",
        "https://alt.crystall1ne.dev",
        "https://mikevillarroel.github.io/mikebuilds-source/originals.json"
    ].compactMap(URL.init(string:))

    private var filteredSources: [AltSource] {
        sources.filter {
            searchText.isEmpty ||
            ($0.name?.localizedCaseInsensitiveContains(searchText) ?? false) ||
            ($0.sourceURL?.absoluteString.localizedCaseInsensitiveContains(searchText) ?? false)
        }
    }

    private var filteredRecommendedSources: [(url: URL, data: ASRepository)] {
        recommendedSources.filter {
            searchText.isEmpty ||
            ($0.data.name?.localizedCaseInsensitiveContains(searchText) ?? false) ||
            $0.url.absoluteString.localizedCaseInsensitiveContains(searchText)
        }
    }

    @FetchRequest(
        entity: AltSource.entity(),
        sortDescriptors: [NSSortDescriptor(keyPath: \AltSource.name, ascending: true)],
        animation: .snappy
    ) private var sources: FetchedResults<AltSource>

    var body: some View {
        NBNavigationView(.localized("Sources")) {
            GeometryReader { geometry in
                let columnSpacing: CGFloat = 12
                let horizontalPadding: CGFloat = 14
                let columnWidth = (geometry.size.width - horizontalPadding * 2 - columnSpacing) / 2

                ScrollView(.vertical) {
                    HStack(alignment: .top, spacing: columnSpacing) {
                        // LEFT: DEFAULT SOURCES
                        VStack(alignment: .leading, spacing: 10) {
                            columnHeader("Nguồn Mặc Định", count: filteredRecommendedSources.count)

                            if isLoadingRecommended && recommendedSources.isEmpty {
                                ProgressView()
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 20)
                            } else if filteredRecommendedSources.isEmpty {
                                Text("Không Tìm Thấy Nguồn Mặc Định")
                                    .font(.footnote)
                                    .foregroundStyle(.secondary)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .padding(8)
                            } else {
                                LazyVStack(spacing: 7) {
                                    ForEach(filteredRecommendedSources, id: \.url) { item in
                                        let sourceID = item.data.id ?? item.url.absoluteString
                                        let installedSource = sources.first {
                                            $0.identifier == sourceID || $0.sourceURL == item.url
                                        }

                                        defaultSourceCard(
                                            item: item,
                                            installedSource: installedSource
                                        )
                                    }
                                }
                            }
                        }
                        .frame(width: columnWidth, alignment: .topLeading)

                        // RIGHT: ADDED SOURCES
                        VStack(alignment: .leading, spacing: 10) {
                            columnHeader("Nguồn Đã Thêm", count: filteredSources.count)

                            NavigationLink {
                                SourceAppsView(object: Array(sources), viewModel: viewModel)
                            } label: {
                                HStack(spacing: 8) {
                                    Image(systemName: "square.grid.2x2")
                                    Text("Tất Cả Kho Lưu Trữ")
                                        .font(.caption.weight(.semibold))
                                        .lineLimit(2)
                                    Spacer(minLength: 0)
                                    Image(systemName: "chevron.right")
                                        .font(.caption2.weight(.semibold))
                                }
                                .padding(11)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(
                                    Color(.secondarySystemGroupedBackground),
                                    in: RoundedRectangle(cornerRadius: 14, style: .continuous)
                                )
                            }
                            .buttonStyle(.plain)

                            if filteredSources.isEmpty {
                                VStack(spacing: 8) {
                                    Image(systemName: "externaldrive")
                                        .font(.system(size: 27))
                                        .foregroundStyle(.secondary)
                                    Text("Chưa Có Nguồn")
                                        .font(.subheadline.weight(.semibold))
                                    Text("Thêm Nguồn Từ Bên Nguồn Mặc Định Hoặc Ấn Dấu + Ở Góc Trên.")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                        .multilineTextAlignment(.center)
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 24)
                                .padding(.horizontal, 8)
                                .background(
                                    Color(.secondarySystemGroupedBackground),
                                    in: RoundedRectangle(cornerRadius: 14, style: .continuous)
                                )
                            } else {
                                LazyVStack(spacing: 7) {
                                    ForEach(filteredSources) { source in
                                        VStack(alignment: .leading, spacing: 6) {
                                            NavigationLink {
                                                SourceAppsView(object: [source], viewModel: viewModel)
                                            } label: {
                                                SourcesCellView(source: source)
                                                    .frame(maxWidth: .infinity, alignment: .leading)
                                            }
                                            .buttonStyle(.plain)

                                            HStack {
                                                Spacer(minLength: 0)
                                                Button(role: .destructive) {
                                                    Storage.shared.deleteSource(for: source)
                                                } label: {
                                                    Image(systemName: "xmark")
                                                        .font(.system(size: 11, weight: .bold))
                                                        .foregroundStyle(.red)
                                                        .frame(width: 27, height: 27)
                                                        .background(Color.red.opacity(0.10), in: Circle())
                                                }
                                                .buttonStyle(.plain)
                                                .accessibilityLabel("XÃ³a nguá»n")
                                            }
                                        }
                                        .padding(8)
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                        .background(
                                            Color(.secondarySystemGroupedBackground),
                                            in: RoundedRectangle(cornerRadius: 13, style: .continuous)
                                        )
                                    }
                                }
                            }
                        }
                        .frame(width: columnWidth, alignment: .topLeading)
                    }
                    .padding(.horizontal, horizontalPadding)
                    .padding(.top, 12)
                    .padding(.bottom, 24)
                }
                .background(Color(uiColor: .systemGroupedBackground))
            }
            .searchable(text: $searchText, placement: .platform())
            .toolbar {
                NBToolbarButton(
                    systemImage: "plus",
                    style: .icon,
                    placement: .topBarTrailing
                ) {
                    isAddingPresented = true
                }
            }
            .refreshable {
                await viewModel.fetchSources(sources, refresh: true)
                await fetchRecommendedRepositories()
            }
            .sheet(isPresented: $isAddingPresented) {
                SourcesAddView()
            }
            .sheet(item: $selectedRepositoryInfo) { item in
                RepositoryInfoSheet(item: item)
            }
        }
        .task(id: Array(sources)) {
            await viewModel.fetchSources(sources)
        }
        .task {
            await fetchRecommendedRepositories()
        }
    }

    // MARK: - Compact default source card

    private func defaultSourceCard(
        item: (url: URL, data: ASRepository),
        installedSource: AltSource?
    ) -> some View {
        VStack(alignment: .leading, spacing: 7) {
            HStack(alignment: .center, spacing: 7) {
                AsyncImage(url: item.data.currentIconURL) { phase in
                    if let image = phase.image {
                        image.resizable().scaledToFill()
                    } else {
                        ZStack {
                            RoundedRectangle(cornerRadius: 8)
                                .fill(Color(.tertiarySystemFill))
                            Image(systemName: "shippingbox")
                                .font(.system(size: 15))
                                .foregroundStyle(.secondary)
                        }
                    }
                }
                .frame(width: 34, height: 34)
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))

                VStack(alignment: .leading, spacing: 2) {
                    Text(item.data.name ?? "Không Rõ Tên")
                        .font(.system(size: 11.5, weight: .semibold))
                        .foregroundStyle(.primary)
                        .lineLimit(3)
                        .fixedSize(horizontal: false, vertical: true)

                    Text(item.url.absoluteString)
                        .font(.system(size: 8.5))
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                        .truncationMode(.middle)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .layoutPriority(1)
            }

            HStack(spacing: 7) {
                Button {
                    selectedRepositoryInfo = RepositoryInfoItem(
                        url: item.url,
                        name: item.data.name ?? "Không Rõ Tên",
                        identifier: item.data.id
                    )
                } label: {
                    Image(systemName: "exclamationmark")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundStyle(.secondary)
                        .frame(width: 27, height: 27)
                        .background(Color(.tertiarySystemFill), in: Circle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Thông Tin Nguồn")

                Spacer(minLength: 0)

                if let installedSource {
                    Button(role: .destructive) {
                        Storage.shared.deleteSource(for: installedSource)
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundStyle(.red)
                            .frame(width: 27, height: 27)
                            .background(Color.red.opacity(0.10), in: Circle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("XÃ³a nguá»n")
                } else {
                    Button {
                        Storage.shared.addSource(item.url, repository: item.data) { error in
                            if let error {
                                Logger.misc.error("Failed to add source: \(error.localizedDescription)")
                            }
                        }
                    } label: {
                        Image(systemName: "plus")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundStyle(.blue)
                            .frame(width: 27, height: 27)
                            .background(Color.blue.opacity(0.12), in: Circle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Thêm Nguồn")
                }
            }
        }
        .padding(7)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            Color(.secondarySystemGroupedBackground),
            in: RoundedRectangle(cornerRadius: 12, style: .continuous)
        )
    }

    private func columnHeader(_ title: String, count: Int) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 5) {
            Text(title)
                .font(.system(size: 13, weight: .bold))
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
            Text(count.description)
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
                .padding(.horizontal, 7)
                .padding(.vertical, 3)
                .background(Color(.tertiarySystemFill), in: Capsule())
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func fetchRecommendedRepositories() async {
        guard !isLoadingRecommended else { return }

        await MainActor.run {
            isLoadingRecommended = true
        }
        defer {
            Task { @MainActor in
                isLoadingRecommended = false
            }
        }

        let urls = recommendedSourceURLs
        let service = dataService

        let fetched = await withTaskGroup(
            of: (URL, ASRepository?).self,
            returning: [(url: URL, data: ASRepository)].self
        ) { group in
            for url in urls {
                group.addTask {
                    await withCheckedContinuation { continuation in
                        service.fetch(from: url) { (result: Result<ASRepository, Error>) in
                            switch result {
                            case .success(let repository):
                                continuation.resume(returning: (url, repository))
                            case .failure(let error):
                                Logger.misc.error("Failed to fetch recommended source \(url): \(error.localizedDescription)")
                                continuation.resume(returning: (url, nil))
                            }
                        }
                    }
                }
            }

            var results: [(url: URL, data: ASRepository)] = []
            for await (url, repository) in group {
                if let repository {
                    results.append((url: url, data: repository))
                }
            }
            return results.sorted {
                ($0.data.name ?? "").localizedCaseInsensitiveCompare($1.data.name ?? "") == .orderedAscending
            }
        }

        await MainActor.run {
            recommendedSources = fetched
            isLoadingRecommended = false
        }
    }
}

// MARK: - Repository information

private struct RepositoryInfoItem: Identifiable {
    let id = UUID()
    let url: URL
    let name: String
    let identifier: String?
}

private struct RepositoryInfoSheet: View {
    let item: RepositoryInfoItem
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                LabeledContent("Tên Nguồn", value: item.name)
                LabeledContent("URL Nguồn") {
                    Text(item.url.absoluteString)
                        .textSelection(.enabled)
                }
                if let identifier = item.identifier, !identifier.isEmpty {
                    LabeledContent("Mã Nguồn", value: identifier)
                }
            }
            .navigationTitle("Thông Tin Nguồn")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Đóng") {
                        dismiss()
                    }
                }
            }
        }
        .presentationDetents([.medium, .large])
    }
}
