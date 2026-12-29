import SwiftUI
import UIKit

struct SignZWallpaperSettingsView: View {
    @ObservedObject private var engine = SignZLiquidGlassEngine.shared
    @State private var showPicker = false
    @State private var showSaveError = false

    var body: some View {
        ZStack {
            SignZAppWallpaper()
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    Text("Hình nền chính")
                        .font(.title2.bold())

                    Group {
                        if let image = engine.wallpaper {
                            Image(uiImage: image)
                                .resizable()
                                .scaledToFill()
                                .frame(height: 300)
                                .frame(maxWidth: .infinity)
                                .clipped()
                        } else {
                            RoundedRectangle(cornerRadius: 20)
                                .fill(.ultraThinMaterial)
                                .frame(height: 220)
                                .overlay {
                                    VStack(spacing: 8) {
                                        Image(systemName: "photo")
                                            .font(.system(size: 34))
                                        Text("Chưa chọn hình nền")
                                    }
                                    .foregroundStyle(.secondary)
                                }
                        }
                    }
                    .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                    .overlay {
                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                            .strokeBorder(.white.opacity(0.65), lineWidth: 1)
                    }

                    Toggle("Hiển thị hình nền", isOn: $engine.wallpaperEnabled)
                        .padding(15)
                        .signZGlass(cornerRadius: 16)

                    Button {
                        showPicker = true
                    } label: {
                        Label("Chọn ảnh từ thư viện", systemImage: "photo.on.rectangle")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(SignZGlassButtonStyle())

                    if engine.wallpaper != nil {
                        Button(role: .destructive) {
                            engine.removeWallpaper()
                        } label: {
                            Label("Xóa hình nền", systemImage: "trash")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(SignZGlassButtonStyle())
                    }

                    Text("Ảnh gốc được giữ nguyên độ nét. Các nút và thẻ sử dụng vật liệu kính trong suốt riêng.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .padding(.horizontal, 4)
                }
                .padding()
            }
        }
        .navigationTitle("Hình nền & Kính lỏng")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showPicker) {
            SignZImagePicker { image in
                guard let image else { return }
                if !engine.setWallpaper(image) { showSaveError = true }
            }
        }
        .alert("Không thể lưu ảnh", isPresented: $showSaveError) {
            Button("Đóng", role: .cancel) {}
        } message: {
            Text("Hãy thử chọn một ảnh khác hoặc kiểm tra dung lượng thiết bị.")
        }
    }
}

private struct SignZImagePicker: UIViewControllerRepresentable {
    let onPick: (UIImage?) -> Void

    func makeCoordinator() -> Coordinator { Coordinator(onPick: onPick) }

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.sourceType = .photoLibrary
        picker.allowsEditing = true
        picker.delegate = context.coordinator
        return picker
    }

    func updateUIViewController(_ controller: UIImagePickerController, context: Context) {}

    final class Coordinator: NSObject, UINavigationControllerDelegate, UIImagePickerControllerDelegate {
        let onPick: (UIImage?) -> Void
        init(onPick: @escaping (UIImage?) -> Void) { self.onPick = onPick }

        func imagePickerController(
            _ picker: UIImagePickerController,
            didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]
        ) {
            let image = (info[.editedImage] ?? info[.originalImage]) as? UIImage
            picker.dismiss(animated: true) { self.onPick(image) }
        }

        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            picker.dismiss(animated: true) { self.onPick(nil) }
        }
    }
}
