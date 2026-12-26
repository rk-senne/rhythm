import Foundation

struct LivingRhythm: Equatable, Sendable {
    var focusedDays: [Date] = []

    init(focusDates: [Date] = [], calendar: Calendar = .current) {
        focusedDays = Array(Set(focusDates.map { calendar.startOfDay(for: $0) })).sorted()
    }

    func weekCount(now: Date = .now, calendar: Calendar = .current) -> Int {
        guard let week = calendar.dateInterval(of: .weekOfYear, for: now) else { return 0 }
        return focusedDays.filter { week.contains($0) && $0 <= now }.count
    }

    var stage: String {
        switch focusedDays.count {
        case 30...: "Resonance"
        case 15...: "Harmony"
        case 5...: "Awakening"
        case 1...: "Origin"
        default: "Begin when ready"
        }
    }

    var stageIndex: Int {
        switch focusedDays.count {
        case 30...: 4
        case 15...: 3
        case 5...: 2
        case 1...: 1
        default: 0
        }
    }
}
