//
//  SourcesView.swift
//  SignZ
//
//  Sources tab with built-in recommended repositories.
//

import CoreData
import AltSourceKit
import SwiftUI
import NimbleViews
import NimbleJSON
import OSLog

struct SourcesView: View {
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass

    @StateObject private var viewModel = SourcesViewModel.shared
    @State private var _isAddingPresenting = false
    @State private var _searchText = ""
    @State private var _recommendedSourcesData: [(url: URL, data: ASRepository)] = []
    @State private var _isLoadingRecommended = false

    private let _dataService = NBFetchService()

    private let _recommendedSourceURLs: [URL] = [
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

    private var _filteredSources: [AltSource] {
        _sources.filter {
            _searchText.isEmpty ||
            ($0.name?.localizedCaseInsensitiveContains(_searchText) ?? false) ||
            ($0.sourceURL?.absoluteString.localizedCaseInsensitiveContains(_searchText) ?? false)
        }
    }

    private var _filteredRecommendedSources: [(url: URL, data: ASRepository)] {
        _recommendedSourcesData.filter {
            _searchText.isEmpty ||
            ($0.data.name?.localizedCaseInsensitiveContains(_searchText) ?? false) ||
            $0.url.absoluteString.localizedCaseInsensitiveContains(_searchText)
        }
    }

    @FetchRequest(
        entity: AltSource.entity(),
        sortDescriptors: [NSSortDescriptor(keyPath: \AltSource.name, ascending: true)],
        animation: .snappy
    ) private var _sources: FetchedResults<AltSource>

    var body: some View {
        NBNavigationView(.localized("Sources")) {
            GeometryReader { geometry in
                let columnSpacing: CGFloat = 12
                let horizontalPadding: CGFloat = 14
                let columnWidth = (geometry.size.width - horizontalPadding * 2 - columnSpacing) / 2

                ScrollView(.vertical) {
                    HStack(alignment: .top, spacing: columnSpacing) {
                        // LEFT COLUMN â DEFAULT SOURCES
                        VStack(alignment: .leading, spacing: 12) {
                            _columnHeader("Nguá»n Máº·c Äá»nh", count: _filteredRecommendedSources.count)

                            if _isLoadingRecommended && _recommendedSourcesData.isEmpty {
                                ProgressView()
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 24)
                            } else if _filteredRecommendedSources.isEmpty {
                                Text(verbatim: "KhÃ´ng tÃ¬m tháº¥y nguá»n máº·c Äá»nh")
                                    .font(.footnote)
                                    .foregroundStyle(.secondary)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .padding(12)
                            } else {
                                LazyVStack(spacing: 10) {
                                    ForEach(_filteredRecommendedSources, id: \.url) { item in
                                        let sourceID = item.data.id ?? item.url.absoluteString
                                        let installedSource = _sources.first {
                                            $0.identifier == sourceID || $0.sourceURL == item.url
                                        }

                                        VStack(alignment: .leading, spacing: 9) {
                                            FRIconCellView(
                                                title: item.data.name ?? "Unknown",
                                                subtitle: item.url.absoluteString,
                                                iconUrl: item.data.currentIconURL
                                            )
                                            .frame(maxWidth: .infinity, alignment: .leading)

                                            if installedSource != nil {
                                                Button(role: .destructive) {
                                                    if let installedSource {
                                                        Storage.shared.deleteSource(for: installedSource)
                                                    }
                                                } label: {
                                                    Label { Text(verbatim: "XÃ³a") } icon: { Image(systemName: "trash") }
                                                        .font(.caption.weight(.semibold))
                                                        .frame(maxWidth: .infinity)
                                                        .padding(.vertical, 7)
                                                }
                                                .buttonStyle(.bordered)
                                                .tint(.red)
                                            } else {
                                                Button {
                                                    Storage.shared.addSource(item.url, repository: item.data) { error in
                                                        if let error {
                                                            Logger.misc.error("Failed to add source: \(error.localizedDescription)")
                                                        }
                                                    }
                                                } label: {
                                                    Label { Text(verbatim: "ThÃªm") } icon: { Image(systemName: "plus") }
                                                        .font(.caption.weight(.semibold))
                                                        .frame(maxWidth: .infinity)
                                                        .padding(.vertical, 7)
                                                }
                                                .buttonStyle(.bordered)
                                                .tint(.blue)
                                            }
                                        }
                                        .padding(10)
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                                    }
                                }
                            }
                        }
                        .frame(width: columnWidth, alignment: .topLeading)

                        // RIGHT COLUMN â SOURCES ALREADY ADDED
                        VStack(alignment: .leading, spacing: 12) {
                            _columnHeader("Nguá»n ÄÃ£ ThÃªm", count: _filteredSources.count)

                            NavigationLink {
                                SourceAppsView(object: Array(_sources), viewModel: viewModel)
                            } label: {
                                HStack(spacing: 8) {
                                    Image(systemName: "square.grid.2x2")
                                    Text(verbatim: "Táº¥t cáº£ kho lÆ°u trá»¯")
                                        .font(.caption.weight(.semibold))
                                        .lineLimit(2)
                                    Spacer(minLength: 0)
                                    Image(systemName: "chevron.right")
                                        .font(.caption2.weight(.semibold))
                                }
                                .padding(11)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                            }
                            .buttonStyle(.plain)

                            if _filteredSources.isEmpty {
                                VStack(spacing: 8) {
                                    Image(systemName: "externaldrive")
                                        .font(.system(size: 27))
                                        .foregroundStyle(.secondary)
                                    Text(verbatim: "ChÆ°a cÃ³ nguá»n")
                                        .font(.subheadline.weight(.semibold))
                                    Text(verbatim: "ThÃªm nguá»n tá»« cá»t bÃªn trÃ¡i hoáº·c nÃºt + phÃ­a trÃªn.")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                        .multilineTextAlignment(.center)
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 24)
                                .padding(.horizontal, 8)
                                .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                            } else {
                                LazyVStack(spacing: 10) {
                                    ForEach(_filteredSources) { source in
                                        VStack(alignment: .leading, spacing: 8) {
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
                                                    Label { Text(verbatim: "XÃ³a") } icon: { Image(systemName: "trash") }
                                                        .font(.caption.weight(.semibold))
                                                }
                                                .buttonStyle(.borderless)
                                                .tint(.red)
                                            }
                                        }
                                        .padding(10)
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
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
            .searchable(text: $_searchText, placement: .platform())
            .toolbar {
                NBToolbarButton(
                    systemImage: "plus",
                    style: .icon,
                    placement: .topBarTrailing
                ) {
                    _isAddingPresenting = true
                }
            }
            .refreshable {
                await viewModel.fetchSources(_sources, refresh: true)
                await _fetchRecommendedRepositories()
            }
            .sheet(isPresented: $_isAddingPresenting) {
                SourcesAddView()
            }
        }
        .task(id: Array(_sources)) {
            await viewModel.fetchSources(_sources)
        }
        .task {
            await _fetchRecommendedRepositories()
        }
    }

    private func _columnHeader(_ title: String, count: Int) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 5) {
            Text(title)
                .font(.headline.weight(.bold))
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

    private func _fetchRecommendedRepositories() async {
        guard !_isLoadingRecommended else { return }

        await MainActor.run {
            _isLoadingRecommended = true
        }
        defer {
            Task { @MainActor in
                _isLoadingRecommended = false
            }
        }

        let urls = _recommendedSourceURLs
        let service = _dataService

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
            _recommendedSourcesData = fetched
            _isLoadingRecommended = false
        }
    }
}
