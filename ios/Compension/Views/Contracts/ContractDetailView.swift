import SwiftUI

struct ContractDetailView: View {
    let contract: Contract

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                // Hero card
                heroCard

                // Details
                detailSection("Vertragsdaten", items: contractItems)
                if let contributions = contract.contributions {
                    detailSection("Beiträge", items: contributionItems(contributions))
                }
                detailSection("Versicherer", items: insurerItems)
            }
            .padding(16)
        }
        .background(Color.lightGrey)
        .navigationTitle(contract.typeLabel)
        .navigationBarTitleDisplayMode(.inline)
    }

    private var heroCard: some View {
        VStack(spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(contract.insurer)
                        .font(.title3.bold())
                    Text(contract.productName ?? contract.typeLabel)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                statusBadge
            }
            Divider()
            HStack {
                Label(contract.policyNumber, systemImage: "number")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Spacer()
                Text(contract.typeLabel)
                    .font(.caption.bold())
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(Color.pistachio.opacity(0.3))
                    .clipShape(Capsule())
            }
        }
        .padding(20)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .cardShadow, radius: 8, y: 2)
    }

    private var statusBadge: some View {
        Text(contract.statusLabel)
            .font(.caption.bold())
            .foregroundStyle(contract.status.lowercased() == "active" ? .green : .orange)
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background((contract.status.lowercased() == "active" ? Color.green : Color.orange).opacity(0.15))
            .clipShape(Capsule())
    }

    private func detailSection(_ title: String, items: [(String, String)]) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.headline)
                .padding(.leading, 4)
            VStack(spacing: 0) {
                ForEach(Array(items.enumerated()), id: \.offset) { idx, item in
                    HStack {
                        Text(item.0)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        Spacer()
                        Text(item.1)
                            .font(.subheadline.weight(.medium))
                    }
                    .padding(.vertical, 12)
                    .padding(.horizontal, 16)
                    if idx < items.count - 1 { Divider().padding(.leading, 16) }
                }
            }
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 14))
            .shadow(color: .cardShadow, radius: 6, y: 2)
        }
    }

    private var contractItems: [(String, String)] {
        var items: [(String, String)] = []
        if let start = contract.startDate { items.append(("Beginn", formatDate(start))) }
        if let end = contract.endDate { items.append(("Ablauf", formatDate(end))) }
        items.append(("Versicherungsart", contract.typeLabel))
        items.append(("Status", contract.statusLabel))
        return items
    }

    private func contributionItems(_ c: Contributions) -> [(String, String)] {
        var items: [(String, String)] = []
        if let amount = c.totalGrossAmount {
            items.append(("Beitrag", String(format: "%.2f %@", amount, c.currency ?? "EUR")))
        }
        if let period = c.paymentPeriod { items.append(("Zahlweise", period.capitalized)) }
        return items
    }

    private var insurerItems: [(String, String)] {
        [("Versicherungsgesellschaft", contract.insurer),
         ("Versicherungsnummer", contract.policyNumber)]
    }

    private func formatDate(_ iso: String) -> String {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withFullDate]
        guard let date = formatter.date(from: iso) else { return iso }
        let display = DateFormatter()
        display.dateStyle = .medium
        display.locale = Locale(identifier: "de_DE")
        return display.string(from: date)
    }
}
