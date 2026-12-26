import SwiftUI
import ComposableArchitecture

struct TodayView: View {
    let store: StoreOf<AppFeature>
    @State private var preparing = false
    @State private var duration = 90
    @State private var showingRituals = false
    @State private var lowEnergy = false
    @State private var available = 60
    var body: some View {
        if store.timer.isRunning || store.timer.isPaused {
            TimerView(store: store.scope(state: \.timer, action: \.timer))
        } else {
            NavigationStack {
                ScrollView {
                    VStack(alignment: .leading, spacing: 24) {
                        Text("R H Y T H M").font(.caption).tracking(3)
                        Text("Make today meaningful.").font(.system(.largeTitle, design: .serif))
                        Text("One moment of focus at a time.").foregroundStyle(.secondary)
                        ViewThatFits(in: .horizontal) {
                            HStack(alignment: .top, spacing: 20) { focusCard; progressCard }
                            VStack(spacing: 20) { focusCard; progressCard }
                        }
                        Button { showingRituals = true } label: {
                            Label("Take a moment to reset", systemImage: "wind")
                                .frame(maxWidth: .infinity, minHeight: 44)
                        }.buttonStyle(.bordered)
                    }.padding(24).frame(maxWidth: 1000)
                    .frame(maxWidth: .infinity)
                }
                .navigationTitle("Today").navigationBarTitleDisplayMode(.inline)
                .onAppear { store.send(.timeline(.onAppear)) }
                .sheet(isPresented: $preparing) {
                    NavigationStack {
                        Form {
                            Section("Focus duration") {
                                Picker("Minutes", selection: $duration) {
                                    ForEach(Array(Set([25,45,60,90,120,duration])).sorted(), id: \.self) { Text("\($0) min").tag($0) }
                                }
                            }
                            Section("Find a comfortable starting point") {
                                Stepper("Available time: \(available) min", value: $available, in: 25...120, step: 5)
                                Toggle("Keep it short today", isOn: $lowEnergy)
                                let suggested = RhythmIntelligence.suggest(available: available, lowEnergy: lowEnergy, preferred: store.timeline.intelligence.medianMinutes)
                                Button("Use \(suggested) minutes") { duration = suggested }
                                Text("Based on available time and recorded duration, not a focus-quality prediction.").font(.caption)
                            }
                            Button("Start focus") {
                                store.send(.prepareCycle(minutes: duration))
                                preparing = false
                            }.frame(minHeight: 44)
                        }.navigationTitle("Prepare")
                        .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Cancel") { preparing = false } } }
                    }
                }
                .sheet(isPresented: $showingRituals) { StandaloneRitualsView() }
            }
        }
    }
    private var focusCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Your next cycle").font(.caption).tracking(2)
            Text("\(store.timer.focusDuration / 60) minutes").font(.system(.largeTitle, design: .serif))
            Button("Start focus") { store.send(.startCycleRequested) }
                .buttonStyle(RhythmPill())
                .disabled(store.timer.session != nil)
            Button("Customise session") {
                duration = store.timer.focusDuration / 60
                available = max(25, duration)
                lowEnergy = false
                preparing = true
            }.buttonStyle(.bordered)
                .disabled(store.timer.session != nil)
        }.padding(24).frame(minWidth: 260, maxWidth: .infinity, alignment: .leading)
        .foregroundStyle(.white)
        .background(Color(red: 0.47, green: 0.22, blue: 0.17), in: RoundedRectangle(cornerRadius: 24))
    }
    private var progressCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Today's rhythm").font(.system(.title2, design: .serif))
            if store.timeline.loadFailed {
                Text("Couldn’t refresh progress.").font(.caption)
                Button("Try again") { store.send(.timeline(.onAppear)) }
            }
            Text("\(store.timeline.cycles.count) cycles").font(.title2)
            Text("\(store.timeline.cycles.reduce(0) { $0 + $1.duration } / 60) minutes focused")
                .foregroundStyle(.secondary)
        }.padding(24).frame(minWidth: 240, maxWidth: .infinity, alignment: .leading)
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 24))
    }
}
struct StandaloneRitualsView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var selection = 0
    @AppStorage("standaloneHydrationMl") private var hydration = 0
    @AppStorage("standaloneReflection") private var reflection = ""
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    Picker("Ritual", selection: $selection) {
                        Text("Breathe").tag(0); Text("Hydrate").tag(1); Text("Reflect").tag(2)
                    }.pickerStyle(.segmented)
                    if selection == 0 { BreatheView() }
                    else if selection == 1 {
                        Text("\(hydration) ml logged").font(.title)
                        Button("Log 250 ml") { hydration += 250 }.buttonStyle(.borderedProminent)
                        Button("Undo 250 ml") { hydration = max(0, hydration - 250) }.disabled(hydration == 0)
                    } else {
                        Text("What is on your mind?").font(.system(.title, design: .serif))
                        TextEditor(text: $reflection).accessibilityLabel("Reflection draft").frame(minHeight: 180).border(.secondary.opacity(0.3))
                        Text("This is a local draft, not a journal entry.").font(.caption)
                    }
                }.padding(24).frame(maxWidth: 600).frame(maxWidth: .infinity)
            }.navigationTitle("Rituals")
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Close rituals") { dismiss() } } }
        }
    }
}
