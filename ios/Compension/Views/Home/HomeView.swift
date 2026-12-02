import SwiftUI

struct HomeView: View {
    @EnvironmentObject var authManager: AuthManager
    @State private var contracts: [Contract] = []
    @State private var isLoading = true

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Greeting card
                    greetingCard

                    // Quick stats
                    statsRow

                    // Quick actions
                    quickActionsSection

                    // Recent contracts
                    if !contracts.isEmpty {
                        recentContractsSection
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 32)
            }
            .background(Color.lightGrey)
            .navigationTitle("Übersicht")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    NavigationLink(destination: ProfileView()) {
                        userAvatar
                    }
                }
            }
            .task { await loadData() }
            .refreshable { await loadData() }
        }
    }

    // MARK: - Subviews

    private var greetingCard: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(greeting)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Text(authManager.currentUser?.firstName ?? "Mitarbeiter")
                    .font(.title2.bold())
            }
            Spacer()
            Image(systemName: "shield.checkmark.fill")
                .font(.system(size: 36))
                .foregroundStyle(Color.pistachio)
        }
        .padding(20)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .cardShadow, radius: 8, y: 2)
    }

    private var statsRow: some View {
        HStack(spacing: 12) {
            statCard(
                title: "Verträge",
                value: "\(contracts.count)",
                icon: "doc.text.fill",
                color: Color.pistachio
            )
            statCard(
                title: "bAV",
                value: "\(contracts.filter { $0.insuranceType.uppercased() == "BAV" }.count)",
                icon: "building.columns.fill",
                color: Color(hex: "#4CAF50")
            )
            statCard(
                title: "bKV",
                value: "\(contracts.filter { $0.insuranceType.uppercased() == "BKV" }.count)",
                icon: "cross.case.fill",
                color: Color(hex: "#2196F3")
            )
        }
    }

    private func statCard(title: String, value: String, icon: String, color: Color) -> some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .foregroundStyle(color)
                .font(.system(size: 22))
            Text(value)
                .font(.title2.bold())
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .shadow(color: .cardShadow, radius: 6, y: 2)
        .overlay(isLoading ? AnyView(ProgressView().scaleEffect(0.7)) : AnyView(EmptyView()))
    }

    private var quickActionsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Schnellzugriff")
                .font(.headline)
                .padding(.leading, 4)
            HStack(spacing: 12) {
                quickAction(title: "Rechnung\neinreichen", icon: "doc.badge.plus", destination: InvoiceView())
                quickAction(title: "Anna\nfragen", icon: "bubble.left.and.text.bubble.right", destination: AnnaView())
                quickAction(title: "Dokumente", icon: "folder.fill", destination: DocumentsView())
            }
        }
    }

    private func quickAction<D: View>(title: String, icon: String, destination: D) -> some View {
        NavigationLink(destination: destination) {
            VStack(spacing: 10) {
                Image(systemName: icon)
                    .font(.system(size: 24))
                    .foregroundStyle(Color.darkText)
                Text(title)
                    .font(.caption.weight(.medium))
                    .multilineTextAlignment(.center)
                    .foregroundStyle(Color.darkText)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 20)
            .background(Color.pistachio.opacity(0.15))
            .clipShape(RoundedRectangle(cornerRadius: 14))
        }
        .buttonStyle(.plain)
    }

    private var recentContractsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Meine Verträge")
                .font(.headline)
                .padding(.leading, 4)
            ForEach(contracts.prefix(3)) { contract in
                NavigationLink(destination: ContractDetailView(contract: contract)) {
                    ContractRowView(contract: contract)
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var userAvatar: some View {
        Text(authManager.currentUser?.initials ?? "?")
            .font(.caption.bold())
            .foregroundStyle(Color.darkText)
            .frame(width: 34, height: 34)
            .background(Color.pistachio)
            .clipShape(Circle())
    }

    private var greeting: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 5..<12: return "Guten Morgen,"
        case 12..<17: return "Guten Tag,"
        default: return "Guten Abend,"
        }
    }

    private func loadData() async {
        isLoading = true
        do {
            let pid = authManager.currentUser?.personId
            contracts = try await APIClient.shared.fetchContracts(personId: pid)
        } catch {
            // silent fail on home – user can refresh
        }
        isLoading = false
    }
}

// MARK: - Contract Row

struct ContractRowView: View {
    let contract: Contract

    var body: some View {
        HStack(spacing: 14) {
            RoundedRectangle(cornerRadius: 10)
                .fill(contract.insuranceType.uppercased() == "BAV" ? Color.pistachio.opacity(0.2) : Color.blue.opacity(0.1))
                .frame(width: 44, height: 44)
                .overlay(
                    Image(systemName: contract.insuranceType.uppercased() == "BAV" ? "building.columns" : "cross.case")
                        .foregroundStyle(contract.insuranceType.uppercased() == "BAV" ? Color.pistachio : .blue)
                )
            VStack(alignment: .leading, spacing: 2) {
                Text(contract.insurer)
                    .font(.subheadline.weight(.medium))
                Text(contract.policyNumber)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 2) {
                Text(contract.typeLabel)
                    .font(.caption.bold())
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(contract.insuranceType.uppercased() == "BAV" ? Color.pistachio.opacity(0.3) : Color.blue.opacity(0.15))
                    .clipShape(Capsule())
                Text(contract.statusLabel)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(14)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .shadow(color: .cardShadow, radius: 6, y: 2)
    }
}

#Preview {
    HomeView().environmentObject(AuthManager())
}
