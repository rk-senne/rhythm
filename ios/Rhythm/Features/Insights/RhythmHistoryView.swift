import SwiftUI
import Charts

struct RhythmHistoryView: View {
    let intelligence: RhythmIntelligence
    @State private var range = 7
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Your focus history").font(.system(.title2, design: .serif))
            Picker("History range", selection: $range) {
                Text("7 days").tag(7); Text("30 days").tag(30)
            }.pickerStyle(.segmented)
            let days = intelligence.days(range)
            if days.allSatisfy({ $0.seconds == 0 }) {
                Text("Recorded focus time will appear here.").foregroundStyle(.secondary)
            } else {
                Chart(days) { day in
                    BarMark(x: .value("Day", day.date, unit: .day), y: .value("Minutes", Double(day.seconds) / 60))
                        .foregroundStyle(Color(red: 0.45, green: 0.57, blue: 0.45))
                        .accessibilityLabel(day.date.formatted(date: .abbreviated, time: .omitted))
                        .accessibilityValue("\(day.seconds / 60) minutes")
                }.frame(height: 180)
                Text("\(days.reduce(0) { $0 + $1.seconds } / 60) minutes recorded").font(.headline)
            }
            if let median = intelligence.medianMinutes {
                Text("Your median recorded session over the past 30 days is \(median) minutes.").font(.subheadline)
                Text("Duration alone does not measure focus quality.").font(.caption).foregroundStyle(.secondary)
            } else {
                Text("After five recorded sessions, you can see your typical session duration.").font(.caption).foregroundStyle(.secondary)
            }
        }.padding(20).background(.thinMaterial, in: RoundedRectangle(cornerRadius: 20))
    }
}
