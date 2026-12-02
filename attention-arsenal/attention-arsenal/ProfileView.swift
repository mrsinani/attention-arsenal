import SwiftUI

/// PROTOTYPE (UI only, mock data): profile page with connected accounts. Debug builds only —
/// the toolbar button that opens it is compiled out of release builds.
///
/// Calendars note for the real version: the Events tab already reads every calendar on the
/// device through EventKit (`calendars: nil`), so Google/Outlook calendars added in iOS Settings
/// show up together without any in-app sign-in. Only email needs real OAuth per provider.
struct ProfileView: View {
    @Environment(\.dismiss) private var dismiss

    struct MockAccount: Identifiable {
        let id = UUID()
        let provider: String
        let symbol: String
        let detail: String
        var connected: Bool
    }

    @State private var calendars: [MockAccount] = [
        .init(provider: "iCloud", symbol: "icloud.fill", detail: "Personal, Family", connected: true),
        .init(provider: "Google", symbol: "GoogleLogo", detail: "danaid@gmail.com", connected: true),
        .init(provider: "Outlook", symbol: "envelope.badge.fill", detail: "Work calendar", connected: false),
    ]
    @State private var email: [MockAccount] = [
        .init(provider: "Gmail", symbol: "GoogleLogo", detail: "danaid@gmail.com", connected: true),
        .init(provider: "Outlook", symbol: "envelope.badge.fill", detail: "Not connected", connected: false),
    ]
    @State private var showingDeleteConfirm = false

    var body: some View {
        NavigationStack {
            List {
                Section {
                    HStack(spacing: 16) {
                        Text("DS")
                            .font(.title2.weight(.bold))
                            .foregroundStyle(Color("LaunchBackground"))
                            .frame(width: 64, height: 64)
                            .background(Color.primary, in: Circle())
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Danaid Sinani")
                                .font(.title3.weight(.semibold))
                            Label("Signed in with Apple", systemImage: "apple.logo")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .padding(.vertical, 6)
                }

                Section {
                    ForEach($calendars) { $account in accountRow($account) }
                } header: {
                    Text("Calendars")
                } footer: {
                    Text("Events from every connected calendar show together in Events.")
                }

                Section("Email") {
                    ForEach($email) { $account in accountRow($account) }
                }

                Section {
                    Button("Sign out") { dismiss() }
                    Button("Delete account", role: .destructive) { showingDeleteConfirm = true }
                } footer: {
                    Text("Deleting your account removes your synced data. Arsenals on this device stay.")
                }
            }
            .navigationTitle("Profile")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
            .alert("Delete account?", isPresented: $showingDeleteConfirm) {
                Button("Delete", role: .destructive) { dismiss() }
                Button("Cancel", role: .cancel) { }
            } message: {
                Text("This can't be undone.")
            }
        }
    }

    private func accountRow(_ account: Binding<MockAccount>) -> some View {
        HStack(spacing: 14) {
            Group {
                // Asset names (brand logos) render in their own colors; others are SF Symbols.
                if account.wrappedValue.symbol == "GoogleLogo" {
                    Image("GoogleLogo")
                } else {
                    Image(systemName: account.wrappedValue.symbol).font(.title3)
                }
            }
            .frame(width: 30)
            VStack(alignment: .leading, spacing: 2) {
                Text(account.wrappedValue.provider)
                    .font(.body.weight(.medium))
                Text(account.wrappedValue.connected ? account.wrappedValue.detail : "Not connected")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            if account.wrappedValue.connected {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundStyle(.green)
            } else {
                Button("Connect") {
                    withAnimation { account.wrappedValue.connected = true }
                }
                .buttonStyle(.bordered)
                .controlSize(.small)
            }
        }
        .padding(.vertical, 2)
    }
}

#Preview { ProfileView() }
