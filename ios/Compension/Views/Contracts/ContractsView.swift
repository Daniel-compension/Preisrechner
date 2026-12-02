import SwiftUI

struct ContractsView: View {
    @EnvironmentObject var authManager: AuthManager
    @State private var contracts: [Contract] = []
    @State private var isLoading = true
    @State private var errorMessage: String?
    @State private var filter: InsuranceFilter = .all

    enum InsuranceFilter: String, CaseIterable {
        case all = "Alle"
        case bav = "bAV"
        case bkv = "bKV"
    }

    var filtered: [Contract] {
        switch filter {
        case .all: return contracts
        case .bav: return contracts.filter { $0.insuranceType.uppercased() == "BAV" }
        case .bkv: return contracts.filter { $0.insuranceType.uppercased() == "BKV" }
        }
    }

    var body: some View {
        NavigationStack {
            Group {
                if isLoading {
                    ProgressView("Lade Verträge …")
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if let err = errorMessage {
                    errorView(err)
                } else if filtered.isEmpty {
                    emptyView
                } else {
                    contractList
                }
            }
            .background(Color.lightGrey)
            .navigationTitle("Meine Verträge")
            .navigationBarTitleDisplayMode(.large)
            .safeAreaInset(edge: .top) {
                filterPicker
                    .background(Color.lightGrey)
            }
            .task { await loadContracts() }
            .refreshable { await loadContracts() }
        }
    }

    private var filterPicker: some View {
        Picker("Filter", selection: $filter) {
            ForEach(InsuranceFilter.allCases, id: \.self) { f in
                Text(f.rawValue).tag(f)
            }
        }
        .pickerStyle(.segmented)
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
    }

    private var contractList: some View {
        List {
            ForEach(filtered) { contract in
                NavigationLink(destination: ContractDetailView(contract: contract)) {
                    ContractRowView(contract: contract)
                        .listRowInsets(EdgeInsets(top: 4, leading: 16, bottom: 4, trailing: 16))
                }
                .listRowBackground(Color.clear)
                .listRowSeparator(.hidden)
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
    }

    private var emptyView: some View {
        VStack(spacing: 16) {
            Image(systemName: "doc.text.magnifyingglass")
                .font(.system(size: 48))
                .foregroundStyle(.secondary)
            Text("Keine Verträge gefunden")
                .font(.headline)
            Text("Für den Filter \"\(filter.rawValue)\" liegen keine Verträge vor.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func errorView(_ message: String) -> some View {
        VStack(spacing: 16) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 48))
                .foregroundStyle(.orange)
            Text("Fehler beim Laden")
                .font(.headline)
            Text(message)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
            Button("Erneut versuchen") {
                Task { await loadContracts() }
            }
            .buttonStyle(.borderedProminent)
            .tint(Color.pistachio)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func loadContracts() async {
        isLoading = true
        errorMessage = nil
        do {
            let pid = authManager.currentUser?.personId
            contracts = try await APIClient.shared.fetchContracts(personId: pid)
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }
}

#Preview {
    ContractsView().environmentObject(AuthManager())
}
