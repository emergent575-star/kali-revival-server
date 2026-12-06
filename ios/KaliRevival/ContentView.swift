import SwiftUI

struct ContentView: View {
    @State private var username = ""
    @State private var password = ""
    @State private var user: RevivalUser?
    @State private var token: String?
    @State private var isLoading = false
    @State private var errorMessage: String?

    var body: some View {
        NavigationView {
            Group {
                if let user {
                    dashboard(for: user)
                } else {
                    loginScreen
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                if user != nil {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button("Log out") {
                            token = nil
                            user = nil
                            password = ""
                        }
                    }
                }
            }
        }
        .tint(.blue)
    }

    private var loginScreen: some View {
        VStack(spacing: 22) {
            Spacer()
            Image(systemName: "sparkles.rectangle.stack")
                .font(.system(size: 54))
                .foregroundColor(.blue)
            Text("Kali Revival")
                .font(.largeTitle.bold())
            Text("Sign in to your private revival")
                .foregroundColor(.secondary)
            VStack(spacing: 14) {
                TextField("Username", text: $username)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .textFieldStyle(.roundedBorder)
                SecureField("Password", text: $password)
                    .textFieldStyle(.roundedBorder)
                if let errorMessage {
                    Text(errorMessage)
                        .font(.footnote)
                        .foregroundColor(.red)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                Button(action: signIn) {
                    HStack {
                        if isLoading { ProgressView().tint(.white) }
                        Text(isLoading ? "Signing in…" : "Sign in")
                            .bold()
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                }
                .disabled(isLoading || username.isEmpty || password.isEmpty)
            }
            .padding(.horizontal, 28)
            Spacer()
            Text("Private development build")
                .font(.caption)
                .foregroundColor(.secondary)
                .padding(.bottom, 16)
        }
    }

    private func dashboard(for account: RevivalUser) -> some View {
        VStack(spacing: 18) {
            Image(systemName: "person.crop.circle.fill")
                .font(.system(size: 58))
                .foregroundColor(.blue)
            Text("Welcome, \(account.username)")
                .font(.title2.bold())
            Text("You're signed in to Kali Revival.")
                .foregroundColor(.secondary)
            VStack(alignment: .leading, spacing: 10) {
                Label("Account login", systemImage: "checkmark.circle.fill")
                Label("Session verified", systemImage: "lock.shield")
                Label("Game catalogue — coming next", systemImage: "gamecontroller")
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
            .background(Color(.secondarySystemBackground))
            .clipShape(RoundedRectangle(cornerRadius: 14))
            Spacer()
        }
        .padding(24)
        .padding(.top, 30)
    }

    private func signIn() {
        isLoading = true
        errorMessage = nil
        Task {
            do {
                let (account, sessionToken) = try await APIClient.shared.login(
                    username: username.trimmingCharacters(in: .whitespacesAndNewlines),
                    password: password
                )
                await MainActor.run {
                    user = account
                    token = sessionToken
                    isLoading = false
                }
            } catch {
                await MainActor.run {
                    errorMessage = error.localizedDescription
                    isLoading = false
                }
            }
        }
    }
}
