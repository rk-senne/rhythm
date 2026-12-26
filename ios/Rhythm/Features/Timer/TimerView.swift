import SwiftUI
import ComposableArchitecture

struct TimerView: View {
    let store: StoreOf<TimerFeature>
    /// Starting a cycle is routed through the app so the free-tier gate can
    /// intercept (ending is not gated).
    var onStart: () -> Void = {}

    var body: some View {
        NavigationStack {
            ZStack {
                RhythmBackdrop(stage: .ember)
                VStack(spacing: 32) {
                Text("R H Y T H M").font(.caption).tracking(3)
                Text(store.isRunning ? "One thing at a time." : "Find your focus.")
                    .font(.system(.largeTitle, design: .serif))
                    .multilineTextAlignment(.center)
                ZStack {
                    Circle().strokeBorder(.white.opacity(0.35), lineWidth: 1)
                        .frame(width: 250, height: 250).accessibilityHidden(true)
                Text(formatted(store.secondsRemaining))
                    .font(.system(size: 64, weight: .thin, design: .monospaced))
                    .contentTransition(.numericText())
                    .accessibilityLabel(Text(timeAccessibilityLabel(store.secondsRemaining)))
                }

                Button(store.isRunning ? "End focus" : "Start focus") {
                    if store.isRunning {
                        store.send(.stopTapped)
                    } else {
                        onStart()
                    }
                }
                .buttonStyle(RhythmPill())
                .controlSize(.large)
            }
                .padding(24)
                .foregroundStyle(.white)
            }
            .toolbar(.hidden, for: .navigationBar)
        }
    }

    private func formatted(_ seconds: Int) -> String {
        let m = seconds / 60
        let s = seconds % 60
        return String(format: "%02d:%02d", m, s)
    }

    private func timeAccessibilityLabel(_ seconds: Int) -> String {
        let m = seconds / 60, s = seconds % 60
        if m > 0 && s > 0 { return "\(m) minutes \(s) seconds remaining" }
        if m > 0 { return "\(m) minutes remaining" }
        return "\(s) seconds remaining"
    }
}
