import Foundation

// Orchestra REST API client
// V2 endpoints use Bearer token; configure baseURL before first use.
class APIClient {
    static let shared = APIClient()

    // Set to your Orchestra server, e.g. "https://portal.compension.de"
    var baseURL: String = "https://portal.compension.de"
    private let apiPath = "/portal/app/api"

    private var token: String? { UserDefaults.standard.string(forKey: "compension_auth_token") }

    private lazy var session: URLSession = {
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 30
        return URLSession(configuration: config)
    }()

    // MARK: - Auth

    func login(username: String, password: String) async throws -> LoginResponse {
        let body = LoginRequest(username: username, password: password)
        return try await post("/v2/auth/login", body: body, authenticated: false)
    }

    // MARK: - Contracts

    func fetchContracts(personId: String? = nil) async throws -> [Contract] {
        var path = "/v2/contracts"
        if let pid = personId { path += "?personId=\(pid)" }
        let paged: PagedResponse<Contract> = try await get(path)
        return paged.items ?? []
    }

    func fetchContract(id: String) async throws -> Contract {
        return try await get("/v2/contracts/\(id)")
    }

    // MARK: - Documents

    func fetchDocuments(personId: String? = nil) async throws -> [Document] {
        var path = "/v2/documents"
        if let pid = personId { path += "?personId=\(pid)" }
        let paged: PagedResponse<Document> = try await get(path)
        return paged.items ?? []
    }

    // MARK: - Invoice submission

    func submitInvoice(
        contractId: String,
        description: String,
        amount: Double,
        date: String,
        category: String,
        imageData: Data?
    ) async throws -> Bool {
        var request = try buildRequest(path: "/v2/invoices", method: "POST")
        let boundary = "Boundary-\(UUID().uuidString)"
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")

        var body = Data()
        func append(_ string: String) {
            body.append(string.data(using: .utf8)!)
        }
        func field(_ name: String, _ value: String) {
            append("--\(boundary)\r\n")
            append("Content-Disposition: form-data; name=\"\(name)\"\r\n\r\n")
            append("\(value)\r\n")
        }

        field("contractId", contractId)
        field("description", description)
        field("amount", String(amount))
        field("date", date)
        field("category", category)

        if let img = imageData {
            append("--\(boundary)\r\n")
            append("Content-Disposition: form-data; name=\"receipt\"; filename=\"receipt.jpg\"\r\n")
            append("Content-Type: image/jpeg\r\n\r\n")
            body.append(img)
            append("\r\n")
        }
        append("--\(boundary)--\r\n")
        request.httpBody = body

        let (_, response) = try await session.data(for: request)
        guard let http = response as? HTTPURLResponse, http.statusCode < 300 else {
            throw URLError(.badServerResponse)
        }
        return true
    }

    // MARK: - Anna (AI assistant)

    func sendAnnaMessage(_ message: String) async throws -> String {
        struct Req: Codable { let message: String; let context: String }
        struct Res: Codable { let reply: String }
        let body = Req(message: message, context: "bkv-assistant")
        let res: Res = try await post("/v2/assistant/anna", body: body)
        return res.reply
    }

    // MARK: - Generic HTTP

    private func get<T: Decodable>(_ path: String) async throws -> T {
        let request = try buildRequest(path: path, method: "GET")
        return try await execute(request)
    }

    private func post<B: Encodable, T: Decodable>(_ path: String, body: B, authenticated: Bool = true) async throws -> T {
        var request = try buildRequest(path: path, method: "POST", authenticated: authenticated)
        request.httpBody = try JSONEncoder().encode(body)
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        return try await execute(request)
    }

    private func buildRequest(path: String, method: String, authenticated: Bool = true) throws -> URLRequest {
        guard let url = URL(string: baseURL + apiPath + path) else {
            throw URLError(.badURL)
        }
        var request = URLRequest(url: url)
        request.httpMethod = method
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        if authenticated, let t = token {
            request.setValue("Bearer \(t)", forHTTPHeaderField: "Authorization")
        }
        return request
    }

    private func execute<T: Decodable>(_ request: URLRequest) async throws -> T {
        let (data, response) = try await session.data(for: request)
        guard let http = response as? HTTPURLResponse else {
            throw URLError(.badServerResponse)
        }
        if http.statusCode == 401 {
            throw NSError(domain: "auth", code: 401, userInfo: [NSLocalizedDescriptionKey: "Sitzung abgelaufen. Bitte erneut anmelden."])
        }
        guard http.statusCode < 300 else {
            if let apiErr = try? JSONDecoder().decode(ApiError.self, from: data) {
                throw NSError(domain: "api", code: http.statusCode, userInfo: [NSLocalizedDescriptionKey: apiErr.message])
            }
            throw URLError(.badServerResponse)
        }
        return try JSONDecoder().decode(T.self, from: data)
    }
}
