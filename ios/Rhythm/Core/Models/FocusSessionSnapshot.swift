import Foundation

/// A single recoverable local session. A completed snapshot stays on disk until
/// the cycle and its optional recovery data have been committed.
struct FocusSessionSnapshot: Codable, Equatable, Sendable {
    enum Phase: String, Codable, Sendable { case running, paused, finished }
    let id: UUID
    let startedAt: Date
    let plannedSeconds: Int
    var phase: Phase
    var remainingSeconds: Int
    var deadline: Date?
    var endedAt: Date?

    init(id: UUID = UUID(), now: Date, duration: Int) {
        self.id = id
        startedAt = now
        plannedSeconds = max(1, duration)
        remainingSeconds = max(1, duration)
        phase = .running
        deadline = now.addingTimeInterval(TimeInterval(max(1, duration)))
    }

    func remaining(at now: Date) -> Int {
        guard phase == .running, let deadline else { return remainingSeconds }
        return max(0, min(remainingSeconds, Int(ceil(deadline.timeIntervalSince(now)))))
    }

    var elapsedSeconds: Int { max(0, plannedSeconds - remainingSeconds) }

    mutating func pause(at now: Date) {
        guard phase == .running else { return }
        remainingSeconds = remaining(at: now)
        phase = .paused
        deadline = nil
    }

    mutating func resume(at now: Date) {
        guard phase == .paused, remainingSeconds > 0 else { return }
        phase = .running
        deadline = now.addingTimeInterval(TimeInterval(remainingSeconds))
    }

    mutating func finish(at now: Date, early: Bool) {
        guard phase != .finished else { return }
        remainingSeconds = early ? remaining(at: now) : 0
        endedAt = early ? now : min(now, deadline ?? now)
        phase = .finished
        deadline = nil
    }
}
