import SwiftUI
import ComposableArchitecture

struct OnboardingView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let store: StoreOf<OnboardingFeature>

    var body: some View {
        ZStack {
            RhythmBackdrop(stage: store.step == .miniCycle ? .eucalyptus : .porcelain)
            ScrollView {
            VStack(spacing: 32) {
            Spacer()

            switch store.step {
            case .welcome:
                welcomeStep
            case .miniCycle:
                miniCycleStep
            case .duration:
                durationStep
            case .notifications:
                notificationsStep
            case .healthKit:
                healthKitStep
            case .done:
                EmptyView()
            }

            Spacer()

            Button(continueTitle) { store.send(.nextTapped) }
                .buttonStyle(RhythmPill())
                .controlSize(.large)
        }
        .padding(32)
            .frame(maxWidth: .infinity)
            .foregroundStyle(.white)
            }
        }
        .animation(reduceMotion ? nil : .easeInOut, value: store.step)
    }

    private var continueTitle: String {
        switch store.step {
        case .welcome: return "Get started"
        case .miniCycle: return "Continue"
        case .duration: return "Continue"
        case .notifications: return store.notificationsGranted ? "Continue" : "Not now"
        case .healthKit: return "Start using Rhythm"
        case .done: return "Continue"
        }
    }

    private var welcomeStep: some View {
        VStack(spacing: 16) {
            Image(systemName: "moon")
                .font(.system(size: 64))
                .foregroundStyle(.white)
            Text("Find your rhythm.")
                .font(.system(.largeTitle, design: .serif))
            Text("Make time for deep focus and meaningful rest.")
                .multilineTextAlignment(.center)
                .foregroundStyle(.white.opacity(0.85))
        }
    }

    // First-value moment: a real breathing reset, before any permission ask.
    private var miniCycleStep: some View {
        VStack(spacing: 20) {
            Text("Your first reset")
                .font(.system(.title, design: .serif))
            Text("Follow the circle. Four slow breaths — this is how every cycle ends.")
                .font(.subheadline)
                .multilineTextAlignment(.center)
                .foregroundStyle(.white.opacity(0.85))
            BreatheView()
                .frame(maxHeight: 320)
        }
    }

    private var durationStep: some View {
        VStack(spacing: 16) {
            Image(systemName: "timer")
                .font(.system(size: 48))
                .foregroundStyle(.white)
            Text("How long do you focus?")
                .font(.system(.title, design: .serif))
            Text("Choose a focus duration. You can change it in Settings.")
                .foregroundStyle(.white.opacity(0.85))
                .multilineTextAlignment(.center)
            Picker("Duration", selection: Binding(
                get: { store.selectedDuration },
                set: { store.send(.durationSelected($0)) }
            )) {
                Text("45 min").tag(45)
                Text("60 min").tag(60)
                Text("90 min").tag(90)
            }
            .pickerStyle(.segmented)
        }
    }

    private var notificationsStep: some View {
        VStack(spacing: 16) {
            Image(systemName: "bell.badge")
                .font(.system(size: 48))
                .foregroundStyle(.white)
            Text("One gentle nudge")
                .font(.system(.title, design: .serif))
            Text("Allow reminders for the end of a focus session. You can skip this.")
                .multilineTextAlignment(.center)
                .foregroundStyle(.white.opacity(0.85))
            Button(store.notificationsGranted ? "Enabled ✓" : "Enable reminders") {
                store.send(.requestNotifications)
            }
            .buttonStyle(.bordered)
            .disabled(store.notificationsGranted)
            if store.notificationsRequested && !store.notificationsGranted {
                Text("Reminders are unavailable. You can continue or review permissions in iPhone Settings.").font(.caption)
            }
        }
    }

    private var healthKitStep: some View {
        VStack(spacing: 16) {
            Image(systemName: "heart.text.square")
                .font(.system(size: 48))
                .foregroundStyle(.white)
            Text("Track hydration (optional)")
                .font(.system(.title, design: .serif))
            Text("Log water to Apple Health during your rituals. You can skip this.")
                .multilineTextAlignment(.center)
                .foregroundStyle(.white.opacity(0.85))
            Button(store.healthKitGranted ? "Connected ✓" : "Connect Apple Health") {
                store.send(.requestHealthKit)
            }
            .buttonStyle(.bordered)
            .disabled(store.healthKitGranted)
            if store.healthKitRequested && !store.healthKitGranted {
                Text("Apple Health is unavailable. You can continue without it.").font(.caption)
            }
        }
    }
}
