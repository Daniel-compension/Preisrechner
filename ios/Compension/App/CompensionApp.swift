import SwiftUI

@main
struct CompensionApp: App {
    @StateObject private var authManager = AuthManager()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(authManager)
                .tint(Color.pistachio)
        }
    }
}

// MARK: - Brand Colors

extension Color {
    static let pistachio   = Color(hex: "#D3D800")
    static let lightGrey   = Color(hex: "#F7F6F7")
    static let darkText    = Color(hex: "#1A1A2E")
    static let cardShadow  = Color.black.opacity(0.08)
}

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let r = Double((int >> 16) & 0xFF) / 255
        let g = Double((int >> 8)  & 0xFF) / 255
        let b = Double(int         & 0xFF) / 255
        self.init(red: r, green: g, blue: b)
    }
}
