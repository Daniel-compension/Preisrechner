import SwiftUI

struct ProfileView: View {
    @EnvironmentObject var authManager: AuthManager
    @State private var showLogoutConfirm = false
    @State private var serverURL = APIClient.shared.baseURL

    var user: User? { authManager.currentUser }

    var body: some View {
        NavigationStack {
            List {
                // Avatar section
                Section {
                    HStack(spacing: 16) {
                        Text(user?.initials ?? "?")
                            .font(.title.bold())
                            .foregroundStyle(Color.darkText)
                            .frame(width: 64, height: 64)
                            .background(Color.pistachio)
                            .clipShape(Circle())
                        VStack(alignment: .leading, spacing: 4) {
                            Text(user?.fullName ?? "–")
                                .font(.headline)
                            Text(user?.email ?? "")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                    }
                    .padding(.vertical, 8)
                }

                // Links
                Section("Mein Bereich") {
                    NavigationLink(destination: DocumentsView()) {
                        Label("Dokumente & Nachweise", systemImage: "folder.fill")
                    }
                    NavigationLink(destination: ContractsView()) {
                        Label("Meine Verträge", systemImage: "doc.text.fill")
                    }
                }

                // Settings
                Section("Einstellungen") {
                    HStack {
                        Label("Server-URL", systemImage: "server.rack")
                        Spacer()
                        TextField("https://portal.compension.de", text: $serverURL)
                            .multilineTextAlignment(.trailing)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .autocapitalization(.none)
                            .autocorrectionDisabled()
                            .onSubmit { APIClient.shared.baseURL = serverURL }
                    }
                }

                // App info
                Section("App") {
                    HStack {
                        Label("Version", systemImage: "info.circle")
                        Spacer()
                        Text("1.0.0")
                            .foregroundStyle(.secondary)
                    }
                    HStack {
                        Label("Datenschutz", systemImage: "hand.raised.fill")
                        Spacer()
                        Image(systemName: "arrow.up.right")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }

                // Logout
                Section {
                    Button(role: .destructive) {
                        showLogoutConfirm = true
                    } label: {
                        Label("Abmelden", systemImage: "rectangle.portrait.and.arrow.right")
                    }
                }
            }
            .navigationTitle("Profil")
            .navigationBarTitleDisplayMode(.large)
            .alert("Abmelden?", isPresented: $showLogoutConfirm) {
                Button("Abmelden", role: .destructive) { authManager.logout() }
                Button("Abbrechen", role: .cancel) {}
            } message: {
                Text("Sie werden aus dem Mitarbeiter-Portal abgemeldet.")
            }
        }
    }
}

#Preview {
    ProfileView().environmentObject(AuthManager())
}
