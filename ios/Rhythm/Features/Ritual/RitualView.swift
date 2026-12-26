import SwiftUI
import ComposableArchitecture

struct RitualView: View {
    let store: StoreOf<RitualFeature>
    var isSaving = false
    var saveError: String? = nil

    private var atmosphere: RhythmAtmosphere {
        switch store.currentStep {
        case .breathe: .eucalyptus
        case .hydrate: .stillwater
        case .journal: .dusk
        case .complete: .solstice
        }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                RhythmBackdrop(stage: atmosphere)
                ScrollView {
                VStack(spacing: 24) {
                switch store.currentStep {
                case .breathe:
                    BreatheView(onComplete: { store.send(.breathingCompleted) })
                case .hydrate:
                    HydrateView(hydrated: store.hydrated) {
                        store.send(.hydrateToggled)
                    }
                case .journal:
                    JournalView(
                        text: Binding(
                            get: { store.journalText },
                            set: { store.send(.journalTextChanged($0)) }
                        ),
                        selectedMood: store.mood,
                        onMoodSelected: { store.send(.moodSelected($0)) }
                    )
                case .complete:
                    Text("A moment well spent.")
                        .font(.title)
                }

                if store.draftSaveFailed { Text("Couldn’t save your recovery draft. Finish the cycle before closing Rhythm.").font(.caption) }
                if isSaving { ProgressView("Saving your cycle…") }
                if saveError != nil { Text("Couldn’t save. Your focus record is pending. Try again.").font(.callout) }
                Button(store.currentStep == .journal ? "Finish cycle" : store.currentStep == .complete ? "Return to today" : "Continue") { store.send(.nextStep) }
                    .buttonStyle(RhythmPill())
                    .disabled(isSaving)
                if store.currentStep != .complete {
                    Button("Skip remaining recovery") { store.send(.skipRecovery) }
                        .frame(minHeight: 44)
                }
            }
            .padding()
                .frame(maxWidth: .infinity)
                .foregroundStyle(.white)
                }
            }
            .toolbar(.hidden, for: .navigationBar)
        }
    }
}

struct BreatheView: View {
    var onComplete: () -> Void = {}
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.scenePhase) private var scenePhase
    @State private var inhaling = true
    @State private var expansion: CGFloat = 0.62
    @State private var breathCount = 0
    @State private var running = false
    @State private var totalBreaths = 4
    private let seconds = 4.0

    var body: some View {
        VStack(spacing: 20) {
            Text(breathCount == totalBreaths ? "Breathing complete" : !running ? "Breathe at your pace" : inhaling ? "Breathe in" : "Breathe out")
                .font(.title2).multilineTextAlignment(.center)
            BreathingBloom(expansion: reduceMotion ? 0.8 : expansion)
            Text("\(breathCount) of \(totalBreaths) breaths").font(.subheadline)
            Text("Keep each breath comfortable. Stop whenever you need.").font(.caption).multilineTextAlignment(.center)
            if !running && breathCount == 0 {
                Picker("Breaths", selection: $totalBreaths) {
                    Text("4").tag(4); Text("6").tag(6); Text("8").tag(8)
                }.pickerStyle(.segmented)
            }
            Button(running ? "Pause breathing" : breathCount == totalBreaths ? "Breathe again" : breathCount == 0 ? "Begin breathing" : "Resume breathing") {
                if running { running = false }
                else {
                    if breathCount == totalBreaths { breathCount = 0 }
                    running = true
                }
            }.buttonStyle(.bordered).frame(minHeight: 44)
        }
        .task(id: running) {
            guard running else { return }
            while breathCount < totalBreaths {
                guard !Task.isCancelled else { return }
                inhaling = true
                withAnimation(reduceMotion ? nil : .easeInOut(duration: seconds)) { expansion = 1 }
                do { try await Task.sleep(for: .seconds(seconds)) } catch { return }
                guard !Task.isCancelled else { return }
                inhaling = false
                withAnimation(reduceMotion ? nil : .easeInOut(duration: seconds)) { expansion = 0.62 }
                do { try await Task.sleep(for: .seconds(seconds)) } catch { return }
                guard !Task.isCancelled else { return }
                breathCount += 1
            }
            running = false
            onComplete()
        }
        .onChange(of: scenePhase) { _, phase in if phase != .active { running = false } }
    }
}

struct HydrateView: View {
    let hydrated: Bool
    let onTap: () -> Void

    var body: some View {
        VStack {
            Text("Hydrate")
                .font(.system(.largeTitle, design: .serif))
            Button(hydrated ? "Undo water log" : "Log 250 ml", action: onTap)
        }
    }
}

struct JournalView: View {
    @Binding var text: String
    let selectedMood: Mood?
    let onMoodSelected: (Mood?) -> Void

    var body: some View {
        VStack(spacing: 16) {
            Text("Reflect")
                .font(.largeTitle)
            Text("Reflection (optional)").font(.subheadline)
            TextField("How did that feel?", text: $text, axis: .vertical)
                .accessibilityLabel("Reflection (optional)")
                .textFieldStyle(.roundedBorder)
                .lineLimit(3...6)
            MoodPickerView(selectedMood: selectedMood, onMoodSelected: onMoodSelected)
        }
    }
}

struct MoodPickerView: View {
    let selectedMood: Mood?
    let onMoodSelected: (Mood?) -> Void

    var body: some View {
        VStack(spacing: 8) {
            Text("Mood")
                .font(.subheadline)
                .foregroundStyle(.secondary)
            HStack(spacing: 12) {
                ForEach(Mood.allCases, id: \.self) { mood in
                    Button {
                        let newValue: Mood? = selectedMood == mood ? nil : mood
                        onMoodSelected(newValue)
                    } label: {
                        Text(mood.emoji)
                            .font(.title2)
                            .padding(8)
                            .background(
                                Circle()
                                    .fill(selectedMood == mood ? Color.accentColor.opacity(0.2) : Color.clear)
                            )
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(mood.accessibilityLabel)
                    .accessibilityAddTraits(selectedMood == mood ? .isSelected : [])
                }
            }
        }
    }
}

private extension Mood {
    var emoji: String {
        switch self {
        case .great: "😄"
        case .good: "🙂"
        case .neutral: "😐"
        case .low: "😔"
        case .rough: "😣"
        }
    }

    var accessibilityLabel: String {
        switch self {
        case .great: "Great"
        case .good: "Good"
        case .neutral: "Neutral"
        case .low: "Low"
        case .rough: "Rough"
        }
    }
}
