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
            NBListAdaptable {
                // Built-in repository catalogue is shown directly in the Sources tab.
                NBSection(
                    .localized("Default Sources"),
                    secondary: _filteredRecommendedSources.count.description
                ) {
                    if _isLoadingRecommended && _recommendedSourcesData.isEmpty {
                        HStack {
                            ProgressView()
                            Text(.localized("Loading recommended sourcesâ¦"))
                                .foregroundStyle(.secondary)
                        }
                    } else if _filteredRecommendedSources.isEmpty {
                        Text(.localized("No recommended sources found"))
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach(_filteredRecommendedSources, id: \.url) { item in
                            let sourceID = item.data.id ?? item.url.absoluteString
                            let installedSource = _sources.first {
                                $0.identifier == sourceID ||
                                $0.sourceURL == item.url
                            }

                            HStack(spacing: 12) {
                                FRIconCellView(
                                    title: item.data.name ?? .localized("Unknown"),
                                    subtitle: item.url.absoluteString,
                                    iconUrl: item.data.currentIconURL
                                )

                                Spacer(minLength: 8)

                                if installedSource != nil {
                                    Button(role: .destructive) {
                                        if let installedSource {
                                            Storage.shared.deleteSource(for: installedSource)
                                        }
                                    } label: {
                                        Text(.localized("Remove"))
                                            .font(.subheadline.weight(.semibold))
                                    }
                                    .tint(.red)
                                } else {
                                    Button {
                                        Storage.shared.addSource(item.url, repository: item.data) { error in
                                            if let error {
                                                Logger.misc.error("Failed to add source: \(error.localizedDescription)")
                                            }
                                        }
                                    } label: {
                                        Text(.localized("Add"))
                                            .font(.subheadline.weight(.semibold))
                                    }
                                    .tint(.blue)
                                }
                            }
                        }
                    }
                } footer: {
                    Text(.localized("Add a recommended repository or remove one that you no longer use."))
                }

                if !_filteredSources.isEmpty {
                    Section {
                        NavigationLink {
                            SourceAppsView(object: Array(_sources), viewModel: viewModel)
                        } label: {
                            let isRegular = horizontalSizeClass != .compact
                            HStack(spacing: 18) {
                                Image("Repositories").appIconStyle()
                                NBTitleWithSubtitleView(
                                    title: .localized("All Repositories"),
                                    subtitle: .localized("See all apps from your sources")
                                )
                            }
                            .padding(isRegular ? 12 : 0)
                            .background(
                                isRegular
                                    ? RoundedRectangle(cornerRadius: 18, style: .continuous)
                                        .fill(Color(.quaternarySystemFill))
                                    : nil
                            )
                        }
                        .buttonStyle(.plain)
                    }

                    NBSection(
                        .localized("Added Sources"),
                        secondary: _filteredSources.count.description
                    ) {
                        ForEach(_filteredSources) { source in
                            NavigationLink {
                                SourceAppsView(object: [source], viewModel: viewModel)
                            } label: {
                                SourcesCellView(source: source)
                            }
                            .buttonStyle(.plain)
                            .swipeActions {
                                Button(role: .destructive) {
                                    Storage.shared.deleteSource(for: source)
                                } label: {
                                    Label(.localized("Delete"), systemImage: "trash")
                                }
                            }
                        }
                    }
                }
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
