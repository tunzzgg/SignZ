//
//  DeviceUDIDView.swift
//  SignZ
//
//  iOS does not expose the hardware UDID to ordinary third-party apps.
//  This view guides the user through a temporary Profile Service flow.
//

import SwiftUI
import UIKit

struct DeviceUDIDView: View {
    private let serviceURL = URL(string: "https://udid.tech/download-profile")!
    private let serviceLink = "https://udid.tech/download-profile"

    var body: some View {
        List {
            Section {
                Label {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Lấy UDID iPhone")
                            .font(.headline)
                        Text("Dùng hồ sơ cấu hình tạm thời để xem UDID thật của thiết bị.")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                } icon: {
                    Image(systemName: "iphone.gen3")
                        .font(.title2)
                        .foregroundStyle(.blue)
                }
                .padding(.vertical, 6)
            }

            Section("Cách thực hiện") {
                instruction("1", "Mở bằng Safari", "Nhấn nút bên dưới. Nếu trình duyệt khác mở ra, sao chép liên kết và mở bằng Safari thường, không dùng Duyệt riêng tư.")
                instruction("2", "Tải hồ sơ", "Trên trang dịch vụ, nhấn Download/Allow để tải hồ sơ cấu hình tạm thời.")
                instruction("3", "Cài đặt hồ sơ", "Mở Cài đặt iPhone → Đã tải về hồ sơ, hoặc Cài đặt chung → VPN & Quản lý thiết bị, rồi xác nhận cài đặt.")
                instruction("4", "Sao chép UDID", "Sau khi hoàn tất, Safari sẽ hiển thị UDID để bạn sao chép.")
            }

            Section {
                Button {
                    UIApplication.shared.open(serviceURL)
                } label: {
                    Label("Mở trang lấy UDID", systemImage: "safari")
                        .frame(maxWidth: .infinity)
                }
                .font(.body.weight(.semibold))

                Button {
                    UIPasteboard.general.string = serviceLink
                } label: {
                    Label("Sao chép liên kết", systemImage: "doc.on.doc")
                        .frame(maxWidth: .infinity)
                }
            }

            Section {
                Label("Lưu ý quyền riêng tư", systemImage: "hand.raised")
                    .font(.headline)
                Text("SignZ không thể tự đọc UDID bằng API iOS công khai. Nút trên mở dịch vụ UDID.tech của bên thứ ba; thiết bị sẽ gửi các thông tin được yêu cầu trong hồ sơ cho dịch vụ đó. Chỉ tiếp tục nếu bạn tin tưởng và đồng ý với chính sách của họ. Không cài hồ sơ không rõ nguồn gốc.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                Link("Cách hoạt động", destination: URL(string: "https://udid.tech/how-does-it-works")!)
                Link("Chính sách và điều khoản", destination: URL(string: "https://udid.tech/privacy-policy")!)
            }
        }
        .navigationTitle("Lấy UDID")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func instruction(_ number: String, _ title: String, _ detail: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Text(number)
                .font(.subheadline.weight(.bold))
                .foregroundStyle(.white)
                .frame(width: 26, height: 26)
                .background(Color.accentColor, in: Circle())

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.body.weight(.medium))
                Text(detail)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(.vertical, 5)
    }
}
