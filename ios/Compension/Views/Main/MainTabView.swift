import SwiftUI

struct MainTabView: View {
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView()
                .tabItem {
                    Label("Übersicht", systemImage: selectedTab == 0 ? "house.fill" : "house")
                }
                .tag(0)

            ContractsView()
                .tabItem {
                    Label("Verträge", systemImage: selectedTab == 1 ? "doc.text.fill" : "doc.text")
                }
                .tag(1)

            InvoiceView()
                .tabItem {
                    Label("Rechnung", systemImage: "plus.circle.fill")
                }
                .tag(2)

            AnnaView()
                .tabItem {
                    Label("Anna", systemImage: selectedTab == 3 ? "bubble.left.and.text.bubble.right.fill" : "bubble.left.and.text.bubble.right")
                }
                .tag(3)

            ProfileView()
                .tabItem {
                    Label("Profil", systemImage: selectedTab == 4 ? "person.fill" : "person")
                }
                .tag(4)
        }
        .tint(Color.pistachio)
    }
}

#Preview {
    MainTabView().environmentObject(AuthManager())
}
