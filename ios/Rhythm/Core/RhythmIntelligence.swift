import Foundation

struct FocusObservation: Equatable, Sendable {
    let startedAt: Date
    let seconds: Int
    let recovered: Bool
}

struct RhythmIntelligence: Equatable, Sendable {
    struct Day: Identifiable, Equatable, Sendable {
        let date: Date
        let seconds: Int
        var id: Date { date }
    }

    let observations: [FocusObservation]
    var count: Int { observations.count }
    var totalSeconds: Int { observations.reduce(0) { $0 + max(0, $1.seconds) } }
    var medianMinutes: Int? {
        guard count >= 5 else { return nil }
        let sorted = observations.map(\.seconds).sorted()
        let mid = sorted.count / 2
        let median = sorted.count.isMultiple(of: 2) ? (Double(sorted[mid - 1]) + Double(sorted[mid])) / 2 : Double(sorted[mid])
        return Int((median / 60).rounded())
    }

    func days(_ length: Int, now: Date = .now, calendar: Calendar = .current) -> [Day] {
        guard length > 0 else { return [] }
        let today = calendar.startOfDay(for: now)
        return (0..<length).reversed().compactMap { offset in
            guard let day = calendar.date(byAdding: .day, value: -offset, to: today) else { return nil }
            let seconds = observations.filter { $0.startedAt <= now && calendar.isDate($0.startedAt, inSameDayAs: day) }.reduce(0) { $0 + max(0, $1.seconds) }
            return Day(date: day, seconds: seconds)
        }
    }

    /// Practical starting point, not a prediction of focus quality.
    static func suggest(available: Int, lowEnergy: Bool, preferred: Int?) -> Int {
        let cap = max(5, min(120, available))
        return min(cap, lowEnergy ? 25 : max(5, min(120, preferred ?? 60)))
    }
}
