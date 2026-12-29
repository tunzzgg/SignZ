//
//  SourcesCellView.swift
//  Feather
//
//  Compact source cell for the two-column Sources screen.
//

import SwiftUI
import NimbleViews
import NukeUI

struct SourcesCellView: View {
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass

    var source: AltSource

    private var isRegular: Bool {
        horizontalSizeClass != .compact
    }

    private var iconSize: CGFloat {
        isRegular ? 48 : 44
    }

    var body: some View {
        HStack(spacing: 10) {
            LazyImage(url: source.iconURL) { state in
                if let image = state.image {
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                } else {
                    ZStack {
                        RoundedRectangle(cornerRadius: 11, style: .continuous)
                            .fill(Color(.tertiarySystemFill))
                        Image(systemName: "shippingbox")
                            .font(.system(size: 19, weight: .regular))
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .frame(width: iconSize, height: iconSize)
            .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 11, style: .continuous)
                    .stroke(Color.primary.opacity(0.06), lineWidth: 0.7)
            }

            VStack(alignment: .leading, spacing: 3) {
                Text(source.name ?? .localized("Unknown"))
                    .font(.system(size: isRegular ? 14 : 12.5, weight: .semibold))
                    .foregroundStyle(.primary)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                    .minimumScaleFactor(0.85)

                Text(source.sourceURL?.absoluteString ?? "")
                    .font(.system(size: isRegular ? 11 : 10))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .truncationMode(.middle)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(isRegular ? 10 : 7)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background {
            if isRegular {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(Color(.quaternarySystemFill))
            }
        }
        .contentShape(Rectangle())
        .swipeActions {
            _actions(for: source)
            _contextActions(for: source)
        }
        .contextMenu {
            _contextActions(for: source)
            Divider()
            _actions(for: source)
        }
    }

    @ViewBuilder
    private func _actions(for source: AltSource) -> some View {
        Button(.localized("Delete"), systemImage: "trash", role: .destructive) {
            Storage.shared.deleteSource(for: source)
        }
    }

    @ViewBuilder
    private func _contextActions(for source: AltSource) -> some View {
        Button(.localized("Copy"), systemImage: "doc.on.clipboard") {
            UIPasteboard.general.string = source.sourceURL?.absoluteString
        }
    }
}
