import SwiftUI
import ComposableArchitecture

struct TimelineView: View {
    let store: StoreOf<TimelineFeature>

    var body: some View {
        NavigationStack {
            List {
                Section {
                    StreakHeaderView(streak: store.streak, message: store.streakMessage)
                }

                Section("Today") {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Your rhythm").font(.system(.title, design: .serif))
                        Text("\(store.cycles.count) recorded cycles").font(.headline)
                        Text("\(store.cycles.reduce(0) { $0 + $1.duration } / 60) minutes of focus").font(.subheadline)
                    }
                    .padding(.vertical, 12)
                    if store.loadFailed {
                        Text("Couldn’t refresh cycles.")
                        Button("Try again") { store.send(.onAppear) }
                    } else if store.cycles.isEmpty {
                        ContentUnavailableView("No cycles yet", systemImage: "clock", description: Text("Start a focus session to build your history."))
                    } else {
                        ForEach(store.cycles) { cycle in
                            HStack {
                                VStack(alignment: .leading) {
                                    Text(cycle.startedAt, style: .time)
                                        .font(.headline)
                                    Text("\(cycle.duration / 60) min focus")
                                        .foregroundStyle(.secondary)
                                }
                                Spacer()
                                if cycle.ritualCompleted {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundStyle(.green)
                                        .accessibilityLabel("Recovery completed")
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Cycles")
            .tint(Color(red: 0.66, green: 0.22, blue: 0.13))
            .onAppear { store.send(.onAppear) }
        }
    }
}

/// Calm, non-punitive streak header (see docs/RESEARCH_FINDINGS_2026.md rec #2).
struct StreakHeaderView: View {
    let streak: GentleStreak
    let message: String

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 8) {
                Image(systemName: "leaf.fill")
                    .foregroundStyle(streak.isActiveToday ? .green : .secondary)
                Text(streak.current == 1 ? "1 day of rhythm" : "\(streak.current) days of rhythm")
                    .font(.headline)
                Spacer()
                if streak.longest > streak.current {
                    Text("best \(streak.longest)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            if !message.isEmpty {
                Text(message)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(.vertical, 4)
        .accessibilityElement(children: .combine)
    }
}
