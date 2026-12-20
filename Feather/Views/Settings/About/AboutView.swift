
import SwiftUI
import NimbleViews

struct AboutView: View {
    var body: some View {
        NBList(.localized("About")) {
            Section {
                VStack(spacing: 8) {
                    FRAppIconView(size: 72)

                    Text("SignZ")
                        .font(.largeTitle)
                        .bold()
                        .foregroundStyle(Color.accentColor)

                    HStack(spacing: 4) {
                        Text(.localized("Version"))
                        Text(Bundle.main.version)
                    }
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity)
            }
            .listRowBackground(EmptyView())

            NBSection(.localized("Credits")) {
                HStack(spacing: 12) {
                    Image(systemName: "person.crop.circle.fill")
                        .font(.system(size: 38))
                        .foregroundStyle(Color.accentColor)

                    VStack(alignment: .leading, spacing: 3) {
                        Text("Tunzg")
                            .font(.headline)

                        Text("Developer")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }

                    Spacer()
                }
                .padding(.vertical, 6)
            }
        }
    }
}
