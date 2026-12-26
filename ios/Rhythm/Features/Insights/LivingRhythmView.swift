import SwiftUI

struct LivingRhythmView: View {
    let progress: LivingRhythm
    @AppStorage("rhythm.weeklyFocusGoal") private var goal = 4
    @AppStorage("rhythm.showLivingRhythm") private var showProgress = true
    @State private var showingMoment = false
    private var count: Int { progress.weekCount() }
    private var safeGoal: Int { min(7, max(1, goal)) }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Toggle("Show personal progress", isOn: $showProgress)
            if showProgress {
                Text("Your weekly rhythm").font(.system(.title2, design: .serif))
                Text("\(count) of \(safeGoal) focus days").font(.headline)
                ProgressView(value: Double(min(count, safeGoal)), total: Double(safeGoal)).tint(.green)
                Stepper("Weekly goal: \(safeGoal) days", value: $goal, in: 1...7)
                Text(count >= safeGoal ? "Your goal is met. Enjoy your rest." : "Rest never erases your progress.")
                    .foregroundStyle(.secondary)
                if progress.stageIndex > 0 {
                    RhythmArtwork(stage: progress.stageIndex).frame(height: 132)
                    Text(progress.stage).font(.system(.title2, design: .serif))
                    Text("\(progress.focusedDays.count) lifetime focus days").foregroundStyle(.secondary)
                    Button { showingMoment = true } label: {
                        Label("Share a Rhythm moment", systemImage: "square.and.arrow.up")
                    }.frame(minHeight: 44)
                    .sheet(isPresented: $showingMoment) { RhythmMomentView(progress: progress) }
                }
            }
        }.padding(20).background(.thinMaterial, in: RoundedRectangle(cornerRadius: 20))
    }
}
