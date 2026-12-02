import SwiftUI

struct DocumentsView: View {
    @EnvironmentObject var authManager: AuthManager
    @State private var documents: [Document] = []
    @State private var isLoading = true
    @State private var searchText = ""
    @State private var selectedDocument: Document?

    var filtered: [Document] {
        guard !searchText.isEmpty else { return documents }
        return documents.filter {
            $0.name.localizedCaseInsensitiveContains(searchText) ||
            $0.typeLabel.localizedCaseInsensitiveContains(searchText)
        }
    }

    var body: some View {
        Group {
            if isLoading {
                ProgressView("Lade Dokumente …")
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if documents.isEmpty {
                emptyView
            } else {
                documentList
            }
        }
        .background(Color.lightGrey)
        .navigationTitle("Dokumente")
        .navigationBarTitleDisplayMode(.large)
        .searchable(text: $searchText, prompt: "Dokument suchen …")
        .task { await loadDocuments() }
        .refreshable { await loadDocuments() }
        .sheet(item: $selectedDocument) { doc in
            DocumentPreviewView(document: doc)
        }
    }

    private var documentList: some View {
        List {
            ForEach(grouped.sorted(by: { $0.key > $1.key }), id: \.key) { year, docs in
                Section(year) {
                    ForEach(docs) { doc in
                        Button {
                            selectedDocument = doc
                        } label: {
                            documentRow(doc)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
    }

    private func documentRow(_ doc: Document) -> some View {
        HStack(spacing: 14) {
            RoundedRectangle(cornerRadius: 8)
                .fill(Color.pistachio.opacity(0.15))
                .frame(width: 40, height: 40)
                .overlay(
                    Image(systemName: iconFor(doc.documentType))
                        .foregroundStyle(Color.pistachio)
                )
            VStack(alignment: .leading, spacing: 2) {
                Text(doc.name)
                    .font(.subheadline.weight(.medium))
                    .lineLimit(1)
                HStack(spacing: 6) {
                    Text(doc.typeLabel)
                        .font(.caption2)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Color.secondary.opacity(0.12))
                        .clipShape(Capsule())
                    Text(formatDate(doc.date))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            Spacer()
            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(.vertical, 4)
    }

    private var emptyView: some View {
        VStack(spacing: 16) {
            Image(systemName: "folder")
                .font(.system(size: 48))
                .foregroundStyle(.secondary)
            Text("Keine Dokumente")
                .font(.headline)
            Text("Hier werden Ihre Versicherungsunterlagen und Bescheinigungen angezeigt.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    // Group documents by year of date
    private var grouped: [String: [Document]] {
        Dictionary(grouping: filtered) { doc in
            String(doc.date.prefix(4))
        }
    }

    private func iconFor(_ type: String) -> String {
        switch type.lowercased() {
        case "policy": return "doc.text.fill"
        case "invoice": return "eurosign.circle.fill"
        case "certificate": return "checkmark.seal.fill"
        default: return "doc.fill"
        }
    }

    private func formatDate(_ str: String) -> String {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withFullDate]
        guard let date = formatter.date(from: str) else { return str }
        let display = DateFormatter()
        display.dateStyle = .medium
        display.locale = Locale(identifier: "de_DE")
        return display.string(from: date)
    }

    private func loadDocuments() async {
        isLoading = true
        do {
            let pid = authManager.currentUser?.personId
            documents = try await APIClient.shared.fetchDocuments(personId: pid)
        } catch {}
        isLoading = false
    }
}

// MARK: - Document Preview

struct DocumentPreviewView: View {
    let document: Document
    @Environment(\.dismiss) private var dismiss
    @State private var isDownloading = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                Image(systemName: "doc.richtext.fill")
                    .font(.system(size: 72))
                    .foregroundStyle(Color.pistachio)
                    .padding(.top, 40)

                VStack(spacing: 8) {
                    Text(document.name)
                        .font(.title3.bold())
                        .multilineTextAlignment(.center)
                    Text(document.typeLabel)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    Text(document.date)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .padding(.horizontal, 24)

                Spacer()

                if document.downloadUrl != nil {
                    Button {
                        downloadDocument()
                    } label: {
                        Label(isDownloading ? "Wird geladen …" : "Herunterladen", systemImage: "arrow.down.circle.fill")
                            .font(.headline)
                            .foregroundStyle(Color.darkText)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.pistachio)
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                    }
                    .disabled(isDownloading)
                    .padding(.horizontal, 24)
                    .padding(.bottom, 32)
                }
            }
            .navigationTitle("Dokument")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Fertig") { dismiss() }
                }
            }
        }
    }

    private func downloadDocument() {
        guard let urlStr = document.downloadUrl, let url = URL(string: urlStr) else { return }
        isDownloading = true
        UIApplication.shared.open(url) { _ in isDownloading = false }
    }
}

#Preview {
    DocumentsView().environmentObject(AuthManager())
}
