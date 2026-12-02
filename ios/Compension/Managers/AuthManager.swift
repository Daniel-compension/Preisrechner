import Foundation
import Combine

class AuthManager: ObservableObject {
    @Published var isLoggedIn: Bool = false
    @Published var currentUser: User?
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?

    private let tokenKey = "compension_auth_token"
    private let userKey = "compension_user"

    var token: String? {
        get { UserDefaults.standard.string(forKey: tokenKey) }
        set {
            if let v = newValue {
                UserDefaults.standard.set(v, forKey: tokenKey)
            } else {
                UserDefaults.standard.removeObject(forKey: tokenKey)
            }
        }
    }

    init() {
        restoreSession()
    }

    private func restoreSession() {
        guard let savedToken = token, !savedToken.isEmpty else { return }
        if let data = UserDefaults.standard.data(forKey: userKey),
           let user = try? JSONDecoder().decode(User.self, from: data) {
            currentUser = user
            isLoggedIn = true
        }
    }

    @MainActor
    func login(username: String, password: String) async {
        isLoading = true
        errorMessage = nil
        do {
            let result = try await APIClient.shared.login(username: username, password: password)
            token = result.token
            if let user = result.user {
                currentUser = user
                if let data = try? JSONEncoder().encode(user) {
                    UserDefaults.standard.set(data, forKey: userKey)
                }
            }
            isLoggedIn = true
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }

    func logout() {
        token = nil
        currentUser = nil
        UserDefaults.standard.removeObject(forKey: userKey)
        isLoggedIn = false
    }
}
