import SwiftUI

struct LivingRhythmView: View {
    let progress: LivingRhythm
    @AppStorage("rhythm.weeklyFocusGoal") private var goal = 4
    @AppStorage("rhythm.showLivingRhythm") private var showProgress = true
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
                    Canvas { context, size in
                        let center = CGPoint(x: size.width / 2, y: size.height / 2)
                        for i in 0..<(progress.stageIndex * 8) {
                            let angle = Double(i) * 2 * Double.pi / Double(progress.stageIndex * 8)
                            let end = CGPoint(x: center.x + cos(angle) * 55, y: center.y + sin(angle) * 55)
                            var path = Path()
                            path.move(to: center)
                            path.addQuadCurve(to: end, control: CGPoint(x: center.x + sin(angle) * 45, y: center.y - cos(angle) * 45))
                            context.stroke(path, with: .color(Color(red: 0.77, green: 0.64, blue: 0.42)), lineWidth: 1.5)
                        }
                    }.frame(height: 132).accessibilityHidden(true)
                    Text(progress.stage).font(.system(.title2, design: .serif))
                    Text("\(progress.focusedDays.count) lifetime focus days").foregroundStyle(.secondary)
                    ShareLink(item: "Time well spent. I’m finding my rhythm, one focus day at a time.") {
                        Label("Share a Rhythm moment", systemImage: "square.and.arrow.up")
                    }.frame(minHeight: 44)
                }
            }
        }.padding(20).background(.thinMaterial, in: RoundedRectangle(cornerRadius: 20))
    }
}
