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
            NSSortDescriptor(keyPath: \CertificatePair.date, ascending: false)
        ],
        animation: .snappy
    )
    private var _certificates: FetchedResults<CertificatePair>

    private var _bindingSelectedCert: Binding<Int>?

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
                return _certificates.firstIndex(where: { $0.isDefault == true }) ?? 0
            },
            set: { newIndex in
                guard _certificates.indices.contains(newIndex) else { return }
                _storedSelectedCertUUID = _certificates[newIndex].uuid ?? ""
            }
        )
    }

    init(selectedCert: Binding<Int>? = nil) {
        _bindingSelectedCert = selectedCert
    }

    var body: some View {
        ScrollView {
            LazyVStack(spacing: 9) {
                ForEach(Array(_certificates.enumerated()), id: \.element.objectID) { index, cert in
                    _certificateRow(cert, index: index)
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
        }
        .navigationTitle(.localized("Certificates"))
        .overlay {
            if _certificates.isEmpty {
                if #available(iOS 17, *) {
                    ContentUnavailableView {
                        Label(
                            .localized("No Certificates"),
                            systemImage: "questionmark.folder.fill"
                        )
                    } description: {
                        Text(.localized("Get started signing by importing your first certificate."))
                    } actions: {
                        Button {
                            _activeSheet = .add
                        } label: {
                            NBButton(.localized("Import"), style: .text)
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
            TextField(.localized("Nickname"), text: $_newNickname)
            Button(.localized("Cancel"), role: .cancel) {}
            Button(.localized("OK")) {
                let trimmed = _newNickname.trimmingCharacters(in: .whitespacesAndNewlines)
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
                let deletingSelected = cert.uuid == _storedSelectedCertUUID
                Storage.shared.deleteCertificate(for: cert)
                if deletingSelected {
                    _storedSelectedCertUUID = ""
                }
            }
            Button(.localized("Cancel"), role: .cancel) {}
        } message: { _ in
            Text(.localized("Are you sure you want to delete this certificate?"))
        }
    }
}

private extension CertificatesView {
    @ViewBuilder
    func _certificateRow(_ cert: CertificatePair, index: Int) -> some View {
        let cornerRadius: CGFloat = {
            if #available(iOS 26.0, *) { return 20 }
            return 14
        }()
        let isSelected = _selectedCertBinding.wrappedValue == index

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
                guard cert.isDefault != true else { return }
                _certToDelete = cert
                _isDeleteConfirming = true
            }
        )
        .background {
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .fill(Color(uiColor: .secondarySystemGroupedBackground))
        }
        .overlay {
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .strokeBorder(
                    isSelected ? Color.accentColor : Color.clear,
                    lineWidth: 2
                )
                .allowsHitTesting(false)
        }
    }
}
