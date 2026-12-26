import SwiftUI
import ComposableArchitecture
struct InsightsView: View {
    let store: StoreOf<TimelineFeature>
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    Text("Notice your rhythm.").font(.system(.largeTitle, design: .serif))
                    Text("Today’s activity and personal progress").foregroundStyle(.secondary)
                    if store.loadFailed {
                        Text("Couldn’t refresh insights.")
                        Button("Try again") { store.send(.onAppear) }
                    } else if store.cycles.isEmpty {
                        ContentUnavailableView("No insights yet", systemImage: "leaf", description: Text("Complete a focus cycle to see your progress."))
                    } else {
                        LazyVGrid(columns: [GridItem(.adaptive(minimum: 150))], spacing: 16) {
                            metric("Focus minutes", "\(store.cycles.reduce(0) { $0 + $1.duration } / 60)")
                            metric("Cycles", "\(store.cycles.count)")
                            metric("Cycles with recovery", "\(store.cycles.filter { $0.ritualCompleted }.count)")
                            
                        }
                    }
                    if !store.loadFailed {
                        RhythmHistoryView(intelligence: store.intelligence)
                        LivingRhythmView(progress: store.livingRhythm)
                    }
                }.padding(24).frame(maxWidth: 900).frame(maxWidth: .infinity)
            }.navigationTitle("Insights").onAppear { store.send(.onAppear) }
        }
    }
    private func metric(_ label: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(value).font(.system(.title, design: .serif))
            Text(label).font(.subheadline).foregroundStyle(.secondary)
        }.padding(16).frame(maxWidth: .infinity, alignment: .leading)
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 16))
    }
}
