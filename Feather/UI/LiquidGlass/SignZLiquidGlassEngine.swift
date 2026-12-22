import SwiftUI
import UIKit
import Combine

/// Central appearance and wallpaper service for SignZ.
@MainActor
final class SignZLiquidGlassEngine: ObservableObject {
    static let shared = SignZLiquidGlassEngine()

    @Published private(set) var wallpaper: UIImage?
    @Published var wallpaperEnabled: Bool {
        didSet { UserDefaults.standard.set(wallpaperEnabled, forKey: Self.enabledKey) }
    }

    private static let enabledKey = "signz.liquidGlass.wallpaperEnabled"
    private let fileName = "signz-main-wallpaper.jpg"

    private init() {
        wallpaperEnabled = UserDefaults.standard.bool(forKey: Self.enabledKey)
        wallpaper = Self.readWallpaper(fileName: fileName)
    }

    private var wallpaperURL: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent(fileName)
    }

    @discardableResult
    func setWallpaper(_ image: UIImage) -> Bool {
        guard let data = image.jpegData(compressionQuality: 0.94) else { return false }
        do {
            try data.write(to: wallpaperURL, options: .atomic)
            wallpaper = image
            wallpaperEnabled = true
            return true
        } catch {
            return false
        }
    }

    func removeWallpaper() {
        try? FileManager.default.removeItem(at: wallpaperURL)
        wallpaper = nil
        wallpaperEnabled = false
    }

    private static func readWallpaper(fileName: String) -> UIImage? {
        let url = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent(fileName)
        guard let data = try? Data(contentsOf: url) else { return nil }
        return UIImage(data: data)
    }

    /// Call once at launch. Keeps UIKit-backed Form/List surfaces transparent.
    static func installGlobalAppearance() {
        UITableView.appearance().backgroundColor = .clear
        UITableViewCell.appearance().backgroundColor = .clear
        UICollectionView.appearance().backgroundColor = .clear

        let navigationAppearance = UINavigationBarAppearance()
        navigationAppearance.configureWithTransparentBackground()
        navigationAppearance.backgroundColor = .clear
        navigationAppearance.shadowColor = .clear
        UINavigationBar.appearance().standardAppearance = navigationAppearance
        UINavigationBar.appearance().scrollEdgeAppearance = navigationAppearance
        UINavigationBar.appearance().compactAppearance = navigationAppearance
    }
}

struct SignZAppWallpaper: View {
    @ObservedObject var engine = SignZLiquidGlassEngine.shared

    var body: some View {
        GeometryReader { proxy in
            Group {
                if engine.wallpaperEnabled, let image = engine.wallpaper {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                        .frame(width: proxy.size.width, height: proxy.size.height)
                        .clipped()
                        // Keep the source image sharp. Only the glass surfaces are translucent.
                        .overlay(Color.black.opacity(0.035))
                } else {
                    Color(uiColor: .systemBackground)
                }
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
    }
}

struct SignZGlassSurface: ViewModifier {
    var cornerRadius: CGFloat = 18
    var material: Material = .ultraThinMaterial

    func body(content: Content) -> some View {
        content
            .background {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(material)
                    .overlay {
                        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                            .strokeBorder(
                                LinearGradient(
                                    colors: [.white.opacity(0.72), .white.opacity(0.16)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 1
                            )
                    }
                    .shadow(color: .black.opacity(0.10), radius: 12, x: 0, y: 5)
            }
    }
}

extension View {
    func signZGlass(cornerRadius: CGFloat = 18, material: Material = .ultraThinMaterial) -> some View {
        modifier(SignZGlassSurface(cornerRadius: cornerRadius, material: material))
    }
}

struct SignZGlassButtonStyle: ButtonStyle {
    var cornerRadius: CGFloat = 15

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .signZGlass(cornerRadius: cornerRadius, material: .thinMaterial)
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .opacity(configuration.isPressed ? 0.82 : 1)
            .animation(.spring(response: 0.25, dampingFraction: 0.72), value: configuration.isPressed)
    }
}
