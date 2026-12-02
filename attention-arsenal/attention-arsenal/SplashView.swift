import SwiftUI

/// Plays once at launch: starts on the exact frame of the static launch screen (LaunchLogo on
/// LaunchBackground, both centered full-screen), then the left "a" slides up and the right "a"
/// slides down while everything fades, revealing the app. ~0.5s total. Follows light/dark mode
/// because the letters are template images tinted with `.primary`.
struct SplashOverlay: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var split = false
    @State private var finished = false

    // Tuning knobs: change these three to adjust the feel.
    /// How far each letter travels (points).
    private let travel: CGFloat = 280
    /// How long the split + fade takes (seconds).
    private let splitDuration: Double = 0.75
    /// Pause on the launch frame first. Keep ≥ ~0.5s or iOS's fading launch snapshot shows as a
    /// ghost "aa" in the original spot.
    private let hold: Duration = .milliseconds(550)

    var body: some View {
        if !finished {
            ZStack {
                Color("LaunchBackground")
                    .opacity(split ? 0 : 1)

                ZStack {
                    Image("SplashLeftA")
                        .renderingMode(.template)
                        .foregroundStyle(.primary)
                        .offset(y: split && !reduceMotion ? -travel : 0)

                    // Background-colored outline keeps the gap where the right "a" crosses the
                    // left one; it travels with the right "a", so the left "a" ends up whole.
                    Group {
                        Image("SplashRightAOutline")
                            .renderingMode(.template)
                            .foregroundStyle(Color("LaunchBackground"))
                        Image("SplashRightA")
                            .renderingMode(.template)
                            .foregroundStyle(.primary)
                    }
                    .offset(y: split && !reduceMotion ? travel : 0)
                }
                .opacity(split ? 0 : 1)
            }
            .ignoresSafeArea()
            .allowsHitTesting(false)
            .task {
                try? await Task.sleep(for: hold)
                withAnimation(reduceMotion ? .easeOut(duration: 0.25) : .easeIn(duration: splitDuration)) {
                    split = true
                }
                try? await Task.sleep(for: .seconds(splitDuration + 0.05))
                finished = true
            }
        }
    }
}

#Preview {
    Color.blue.overlay { SplashOverlay() }
}
