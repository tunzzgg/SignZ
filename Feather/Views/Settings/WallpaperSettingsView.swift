//
//  WallpaperSettingsView.swift
//  SignZ
//

import SwiftUI
import UIKit

struct WallpaperSettingsView: View {
    @State private var showingPhotoPicker = false
    @State private var wallpaper: UIImage? = WallpaperStore.load()

    var body: some View {
        Form {
            Section {
                Group {
                    if let wallpaper {
                        Image(uiImage: wallpaper)
                            .resizable()
                            .scaledToFill()
                    } else {
                        ZStack {
                            RoundedRectangle(cornerRadius: 14)
                                .fill(Color.secondary.opacity(0.12))
                            VStack(spacing: 8) {
                                Image(systemName: "photo")
                                    .font(.system(size: 30))
                                Text("Chưa chọn ảnh nền")
                                    .font(.system(size: 13))
                                    .foregroundColor(.secondary)
                            }
                        }
                    }
                }
                .frame(height: 210)
                .frame(maxWidth: .infinity)
                .clipShape(RoundedRectangle(cornerRadius: 14))
                .listRowInsets(EdgeInsets())
                .padding(.vertical, 8)
            }

            Section {
                Button {
                    showingPhotoPicker = true
                } label: {
                    Label("Chọn ảnh từ thư viện", systemImage: "photo.on.rectangle")
                }

                if wallpaper != nil {
                    Button(role: .destructive) {
                        WallpaperStore.remove()
                        wallpaper = nil
                    } label: {
                        Label("Xóa ảnh nền", systemImage: "trash")
                    }
                }
            } footer: {
                Text("Ảnh được lưu trên thiết bị. Bạn có thể thay đổi hoặc xóa bất cứ lúc nào.")
                    .font(.system(size: 11))
            }
        }
        .navigationTitle("Ảnh nền")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showingPhotoPicker) {
            SignZPhotoPicker { image in
                guard let image else { return }
                if WallpaperStore.save(image) {
                    wallpaper = image
                }
            }
        }
    }
}

private enum WallpaperStore {
    private static let fileName = "signz-wallpaper.jpg"

    private static var fileURL: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent(fileName)
    }

    static func load() -> UIImage? {
        guard let data = try? Data(contentsOf: fileURL) else { return nil }
        return UIImage(data: data)
    }

    @discardableResult
    static func save(_ image: UIImage) -> Bool {
        guard let data = image.jpegData(compressionQuality: 0.88) else { return false }
        do {
            try data.write(to: fileURL, options: .atomic)
            return true
        } catch {
            return false
        }
    }

    static func remove() {
        try? FileManager.default.removeItem(at: fileURL)
    }
}

private struct SignZPhotoPicker: UIViewControllerRepresentable {
    let onImagePicked: (UIImage?) -> Void

    func makeCoordinator() -> Coordinator {
        Coordinator(onImagePicked: onImagePicked)
    }

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.sourceType = .photoLibrary
        picker.delegate = context.coordinator
        picker.allowsEditing = true
        return picker
    }

    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}

    final class Coordinator: NSObject, UINavigationControllerDelegate, UIImagePickerControllerDelegate {
        private let onImagePicked: (UIImage?) -> Void

        init(onImagePicked: @escaping (UIImage?) -> Void) {
            self.onImagePicked = onImagePicked
        }

        func imagePickerController(
            _ picker: UIImagePickerController,
            didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]
        ) {
            let image = (info[.editedImage] ?? info[.originalImage]) as? UIImage
            picker.dismiss(animated: true) {
                self.onImagePicked(image)
            }
        }

        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            picker.dismiss(animated: true) {
                self.onImagePicked(nil)
            }
        }
    }
}
