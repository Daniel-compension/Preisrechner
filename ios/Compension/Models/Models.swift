import Foundation

// MARK: - Auth

struct LoginRequest: Codable {
    let username: String
    let password: String
}

struct LoginResponse: Codable {
    let token: String
    let user: User?
}

// MARK: - User

struct User: Codable, Identifiable {
    let id: String
    let firstName: String
    let lastName: String
    let email: String
    let personId: String?

    var fullName: String { "\(firstName) \(lastName)" }
    var initials: String {
        let f = firstName.prefix(1)
        let l = lastName.prefix(1)
        return "\(f)\(l)".uppercased()
    }
}

// MARK: - Contract

struct Contract: Codable, Identifiable {
    let id: String
    let policyNumber: String
    let insuranceType: String       // "bAV" | "bKV"
    let insurer: String
    let productName: String?
    let startDate: String?
    let endDate: String?
    let status: String
    let contributions: Contributions?

    var statusLabel: String {
        switch status.lowercased() {
        case "active": return "Aktiv"
        case "inactive": return "Inaktiv"
        case "pending": return "Ausstehend"
        default: return status
        }
    }

    var typeLabel: String {
        switch insuranceType.uppercased() {
        case "BAV": return "bAV"
        case "BKV": return "bKV"
        default: return insuranceType
        }
    }
}

struct Contributions: Codable {
    let totalGrossAmount: Double?
    let paymentPeriod: String?
    let currency: String?

    var formattedAmount: String {
        let amount = totalGrossAmount ?? 0
        let formatted = String(format: "%.2f", amount)
        return "\(formatted) \(currency ?? "EUR")"
    }
}

// MARK: - Document

struct Document: Codable, Identifiable {
    let id: String
    let name: String
    let date: String
    let documentType: String
    let downloadUrl: String?

    var typeLabel: String {
        switch documentType.lowercased() {
        case "policy": return "Versicherungsschein"
        case "invoice": return "Rechnung"
        case "certificate": return "Bescheinigung"
        case "notice": return "Mitteilung"
        default: return documentType
        }
    }
}

// MARK: - Invoice Submission

struct InvoiceSubmission {
    var contractId: String = ""
    var description: String = ""
    var amount: String = ""
    var date: Date = Date()
    var receiptImageData: Data? = nil
    var category: InvoiceCategory = .general

    enum InvoiceCategory: String, CaseIterable {
        case general = "Allgemein"
        case dental = "Zahnbehandlung"
        case vision = "Sehhilfe"
        case therapy = "Therapie"
        case hospital = "Krankenhaus"
        case medication = "Medikamente"
        case prevention = "Vorsorge"
    }
}

// MARK: - Anna (AI Assistant)

struct AnnaMessage: Identifiable {
    let id = UUID()
    let content: String
    let isUser: Bool
    let timestamp: Date = Date()
    var isLoading: Bool = false
}

struct AnnaSuggestion: Identifiable {
    let id = UUID()
    let text: String
    let icon: String
}

// MARK: - API Response Wrappers

struct PagedResponse<T: Codable>: Codable {
    let items: [T]?
    let total: Int?
    let page: Int?
    let pageSize: Int?
}

struct ApiError: Codable, Error {
    let message: String
    let code: String?
}
