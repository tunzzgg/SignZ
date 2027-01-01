
//
//  CertificatesView.swift
//  SignZ
//

import SwiftUI
import NimbleViews

struct CertificatesView: View {

    @AppStorage("feather.selectedCertUUID")
    private var _storedSelectedCertUUID: String = ""

    @State private var _activeSheet: ActiveSheet?
    @State private var _isRenamingPresenting = false
    @State private var _isDeleteConfirming = false
    @State private var _certToRename: CertificatePair?
    @State private var _certToDelete: CertificatePair?
    @State private var _newNickname = ""

    @FetchRequest(
        entity: CertificatePair.entity(),
        sortDescriptors: [
            NSSortDescriptor(
                keyPath: \CertificatePair.date,
                ascending: false
            )
        ],
        animation: .snappy
    )
    private var _certificates: FetchedResults<CertificatePair>

    private var _bindingSelectedCert: Binding<Int>?
    private let settingsStyle: Bool

    private enum ActiveSheet: Identifiable {
        case add
        case info(CertificatePair)

        var id: String {
            switch self {
            case .add:
                return "add-certificate"
            case .info(let cert):
                return "info-\(cert.objectID.uriRepresentation().absoluteString)"
            }
        }
    }

    private var _selectedCertBinding: Binding<Int> {
        if let binding = _bindingSelectedCert {
            return binding
        }

        return Binding<Int>(
            get: {
                if let index = _certificates.firstIndex(where: {
                    $0.uuid == _storedSelectedCertUUID
                }) {
                    return index
                }

                return _certificates.firstIndex(where: {
                    $0.isDefault == true
                }) ?? 0
            },
            set: { newIndex in
                guard _certificates.indices.contains(newIndex) else {
                    return
                }

                _storedSelectedCertUUID =
                    _certificates[newIndex].uuid ?? ""
            }
        )
    }

    init(selectedCert: Binding<Int>? = nil, settingsStyle: Bool = false) {
        self.settingsStyle = settingsStyle
        _bindingSelectedCert = selectedCert
    }

    private var settingsContent: some View {
        SignZSettingsPageLayout {
            SignZSettingsHeading(title: "Chứng chỉ")
            if _bindingSelectedCert == nil {
                SignZSettingsCard {
                    SignZSettingsAction(title: .localized("Import"), icon: "plus.circle") {
                        _activeSheet = .add
                    }
                }
            }
            if _certificates.isEmpty {
                SignZSettingsCard {
                    SignZSettingsLabel(title: .localized("No Certificates"), icon: "questionmark.folder")
                    SignZSettingsNote(text: .localized("Get started signing by importing your first certificate."))
                }
            } else {
                ForEach(Array(_certificates.enumerated()), id: \.element.objectID) { index, cert in
                    _certificateRow(cert, index: index)
                }
            }
        }
    }

    private var legacyContent: some View {
        ScrollView(showsIndicators: false) {
            LazyVStack(spacing: 10) {
                ForEach(
                    Array(_certificates.enumerated()),
                    id: \.element.objectID
                ) { index, cert in
                    _certificateRow(cert, index: index)
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
        }
        .background(Color.clear)
        .navigationTitle(.localized("Certificates"))
        .overlay {
            if _certificates.isEmpty {
                if #available(iOS 17.0, *) {
                    ContentUnavailableView {
                        Label(
                            .localized("No Certificates"),
                            systemImage: "questionmark.folder.fill"
                        )
                    } description: {
                        Text(
                            .localized(
                                "Get started signing by importing your first certificate."
                            )
                        )
                    } actions: {
                        Button {
                            _activeSheet = .add
                        } label: {
                            NBButton(
                                .localized("Import"),
                                style: .text
                            )
                        }
                    }
                }
            }
        }
        .toolbar {
            if _bindingSelectedCert == nil {
                NBToolbarButton(
                    systemImage: "plus",
                    style: .icon,
                    placement: .topBarTrailing
                ) {
                    _activeSheet = .add
                }
            }
        }
    }

    var body: some View {
        Group {
            if settingsStyle {
                settingsContent
            } else {
                legacyContent
            }
        }
        .sheet(item: $_activeSheet) { sheet in
            switch sheet {
            case .add:
                CertificatesAddView()
                    .presentationDetents([.medium])

            case .info(let cert):
                CertificatesInfoView(cert: cert)
            }
        }
        .alert(
            .localized("Change Nickname"),
            isPresented: $_isRenamingPresenting,
            presenting: _certToRename
        ) { cert in
            TextField(
                .localized("Nickname"),
                text: $_newNickname
            )

            Button(.localized("Cancel"), role: .cancel) {}

            Button(.localized("OK")) {
                let trimmed = _newNickname.trimmingCharacters(
                    in: .whitespacesAndNewlines
                )

                cert.nickname = trimmed.isEmpty ? nil : trimmed
                Storage.shared.saveContext()
            }
        }
        .confirmationDialog(
            .localized("Delete Certificate"),
            isPresented: $_isDeleteConfirming,
            presenting: _certToDelete
        ) { cert in
            Button(.localized("Delete"), role: .destructive) {
                let deletingSelected =
                    cert.uuid == _storedSelectedCertUUID

                Storage.shared.deleteCertificate(for: cert)

                if deletingSelected {
                    _storedSelectedCertUUID = ""
                }
            }

            Button(.localized("Cancel"), role: .cancel) {}
        } message: { _ in
            Text(
                .localized(
                    "Are you sure you want to delete this certificate?"
                )
            )
        }
    }
}

private extension CertificatesView {

    @ViewBuilder
    func _certificateRow(
        _ cert: CertificatePair,
        index: Int
    ) -> some View {

        let isSelected =
            _selectedCertBinding.wrappedValue == index

        CertificatesCellView(
            cert: cert,
            onSelect: {
                _selectedCertBinding.wrappedValue = index
            },
            onInfo: {
                _activeSheet = .info(cert)
            },
            onRename: {
                _newNickname = cert.nickname ?? ""
                _certToRename = cert
                _isRenamingPresenting = true
            },
            onDelete: {
                guard cert.isDefault != true else {
                    return
                }

                _certToDelete = cert
                _isDeleteConfirming = true
            }
        )
        .padding(5)
        .background {
            RoundedRectangle(
                cornerRadius: 19,
                style: .continuous
            )
            .fill(.ultraThinMaterial)
        }
        .overlay {
            RoundedRectangle(
                cornerRadius: 19,
                style: .continuous
            )
            .stroke(
                isSelected
                    ? Color.accentColor.opacity(0.8)
                    : Color.primary.opacity(0.10),
                lineWidth: isSelected ? 1.5 : 0.7
            )
            .allowsHitTesting(false)
        }
    }
}
