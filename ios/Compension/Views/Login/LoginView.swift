import SwiftUI

struct LoginView: View {
    @EnvironmentObject var authManager: AuthManager
    @State private var username = ""
    @State private var password = ""
    @FocusState private var focusedField: Field?

    enum Field { case username, password }

    var body: some View {
        GeometryReader { geo in
            ScrollView {
                VStack(spacing: 0) {
                    // Header
                    ZStack {
                        Color.pistachio.ignoresSafeArea(edges: .top)
                        VStack(spacing: 16) {
                            Spacer().frame(height: geo.safeAreaInsets.top + 48)
                            Text("C")
                                .font(.system(size: 56, weight: .black, design: .rounded))
                                .foregroundStyle(Color.darkText)
                                .frame(width: 90, height: 90)
                                .background(Color.white)
                                .clipShape(RoundedRectangle(cornerRadius: 24))
                                .shadow(color: .black.opacity(0.12), radius: 12, y: 4)
                            Text("COMPENSION")
                                .font(.system(size: 22, weight: .bold, design: .default))
                                .foregroundStyle(Color.darkText)
                                .tracking(4)
                            Text("Mitarbeiter-Portal")
                                .font(.subheadline)
                                .foregroundStyle(Color.darkText.opacity(0.7))
                            Spacer().frame(height: 48)
                        }
                    }
                    .frame(height: 280)

                    // Form
                    VStack(spacing: 24) {
                        VStack(alignment: .leading, spacing: 8) {
                            Label("E-Mail / Benutzername", systemImage: "person")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            TextField("name@firma.de", text: $username)
                                .keyboardType(.emailAddress)
                                .autocapitalization(.none)
                                .autocorrectionDisabled()
                                .focused($focusedField, equals: .username)
                                .submitLabel(.next)
                                .onSubmit { focusedField = .password }
                                .padding()
                                .background(Color.lightGrey)
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                        }

                        VStack(alignment: .leading, spacing: 8) {
                            Label("Passwort", systemImage: "lock")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            SecureField("••••••••", text: $password)
                                .focused($focusedField, equals: .password)
                                .submitLabel(.done)
                                .onSubmit { Task { await doLogin() } }
                                .padding()
                                .background(Color.lightGrey)
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                        }

                        if let error = authManager.errorMessage {
                            HStack(spacing: 8) {
                                Image(systemName: "exclamationmark.circle.fill")
                                Text(error)
                                    .font(.caption)
                            }
                            .foregroundStyle(.red)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }

                        Button {
                            Task { await doLogin() }
                        } label: {
                            Group {
                                if authManager.isLoading {
                                    ProgressView()
                                        .progressViewStyle(.circular)
                                        .tint(Color.darkText)
                                } else {
                                    Text("Anmelden")
                                        .font(.headline)
                                        .foregroundStyle(Color.darkText)
                                }
                            }
                            .frame(maxWidth: .infinity)
                            .padding()
                        }
                        .background(Color.pistachio)
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                        .disabled(authManager.isLoading || username.isEmpty || password.isEmpty)
                        .opacity((username.isEmpty || password.isEmpty) ? 0.6 : 1)
                    }
                    .padding(24)
                    .background(Color.white)
                    .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                    .padding(.top, -24)
                    .shadow(color: .cardShadow, radius: 20, y: -4)

                    Spacer(minLength: 48)
                }
            }
            .ignoresSafeArea()
            .background(Color.lightGrey)
        }
    }

    private func doLogin() async {
        await authManager.login(username: username, password: password)
    }
}

#Preview {
    LoginView().environmentObject(AuthManager())
}
