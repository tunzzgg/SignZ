
//
//  AppIconView.swift
//  SignZ
//
//  SignZ Default Application Icon
//

import SwiftUI
import NimbleViews

extension AppIconView {

    struct AltIcon: Identifiable {
        var displayName: String
        var author: String
        var key: String?
        var image: UIImage

        var id: String {
            key ?? displayName
        }

        init(
            displayName: String,
            author: String,
            key: String? = nil
        ) {
            self.displayName = displayName
            self.author = author
            self.key = key
            self.image = AppIconView.altImage(key)
        }
    }

    static func altImage(_ name: String?) -> UIImage {
        let fileName =
            (name ?? "AppIcon60x60") + "@2x.png"

        let path = Bundle.main.bundleURL
            .appendingPathComponent(fileName)

        return UIImage(contentsOfFile: path.path)
            ?? UIImage()
    }
}

struct AppIconView: View {

    @Binding var currentIcon: String?

    private let signZIcon = AltIcon(
        displayName: "SignZ",
        author: "Tunzg",
        key: nil
    )

    var body: some View {

        SignZSettingsPageLayout {
            SignZSettingsHeading(title: "Icon ứng dụng")
            SignZSettingsCard {
                defaultIconRow
            }
        }
        .onAppear {
            currentIcon =
                UIApplication.shared.alternateIconName
        }
    }

    private var defaultIconRow: some View {

        Button {

            UIApplication.shared.setAlternateIconName(nil) {
                error in

                if error == nil {
                    currentIcon =
                        UIApplication.shared.alternateIconName
                }
            }

        } label: {

            HStack(spacing: 8) {

                Image(uiImage: signZIcon.image)
                    .appIconStyle()
                    .frame(width: 34, height: 34)

                VStack(alignment: .leading, spacing: 1) {
                    Text("SignZ").font(.system(size: 12, weight: .bold))
                    SignZSettingsNote(text: "Tunzg")
                }

                Spacer()

                if currentIcon == nil {
                    Image(systemName: "checkmark")
                        .font(.headline)
                        .foregroundStyle(.blue)
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("SignZ Default Icon")
    }
}
