import SwiftUI

/// PROTOTYPE (UI only): first-launch welcome / sign-up screen. Buttons don't authenticate yet;
/// every choice just dismisses. Shown only in DEBUG builds (see attention_arsenalApp) so it can't
/// ship by accident. Shape follows TickTick/Todoist (Apple, Google, email) plus a "Not now" path,
/// because the app works fully without an account and App Review pushes back on forced sign-up.
struct WelcomeView: View {
    var onFinish: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            Spacer(minLength: 40)

            Image("LaunchLogo")
                .resizable()
                .scaledToFit()
                .frame(width: 150)

            Text("attention arsenal")
                .font(.system(size: 34, weight: .bold))
                .padding(.top, 28)

            Text("the reminder that never gives up.")
                .font(.title3)
                .foregroundStyle(.secondary)
                .padding(.top, 6)

            Spacer(minLength: 32)

            VStack(spacing: 12) {
                // Apple's sign-in button has to stay at least as prominent as the others.
                signInButton("Continue with Apple", systemImage: "apple.logo", prominent: true)
                signInButton("Continue with Google", image: Image("GoogleLogo"), prominent: false)
                signInButton("Continue with email", systemImage: "envelope.fill", prominent: false)

                Button("Not now", action: onFinish)
                    .font(.body.weight(.medium))
                    .foregroundStyle(.secondary)
                    .padding(.top, 6)
            }
            .padding(.horizontal, 24)

            Text("By continuing you agree to the Terms and Privacy Policy.")
                .font(.caption)
                .foregroundStyle(.tertiary)
                .multilineTextAlignment(.center)
                .padding(.top, 18)
                .padding(.bottom, 8)
                .padding(.horizontal, 40)
        }
        .frame(maxWidth: 500)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color("LaunchBackground").ignoresSafeArea())
    }

    private func signInButton(_ title: String, systemImage: String, prominent: Bool) -> some View {
        signInButton(title, image: Image(systemName: systemImage), prominent: prominent)
    }

    /// `image` is shown as-is, so brand marks like Google's "G" keep their own colors.
    private func signInButton(_ title: String, image: Image, prominent: Bool) -> some View {
        Button(action: onFinish) {
            Label { Text(title) } icon: { image }
                .font(.body.weight(.semibold))
                .frame(maxWidth: .infinity)
                .frame(height: 52)
                // Prominent = inverted (black on light, white on dark), like Apple's own button.
                .foregroundStyle(prominent ? Color("LaunchBackground") : Color.primary)
                .background(prominent ? Color.primary : Color.clear, in: Capsule())
                .overlay(Capsule().strokeBorder(Color.primary.opacity(prominent ? 0 : 0.25), lineWidth: 1))
                .contentShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}

#Preview("Light") { WelcomeView(onFinish: {}) }
#Preview("Dark") { WelcomeView(onFinish: {}).preferredColorScheme(.dark) }
