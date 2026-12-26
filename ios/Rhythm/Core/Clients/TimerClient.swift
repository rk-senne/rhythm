import Foundation
import ComposableArchitecture

@DependencyClient
struct TimerClient {
    var start: @Sendable (Int) async -> AsyncStream<Int> = { _ in .finished }
}

extension TimerClient: DependencyKey {
    static let liveValue = TimerClient(
        start: { duration in
            AsyncStream { continuation in
                let task = Task {
                    let deadline = Date().addingTimeInterval(TimeInterval(max(0, duration)))
                    while !Task.isCancelled {
                        let remaining = max(0, min(duration, Int(ceil(deadline.timeIntervalSinceNow))))
                        continuation.yield(remaining)
                        if remaining == 0 { break }
                        do { try await Task.sleep(for: .milliseconds(250)) } catch { break }
                    }
                    continuation.finish()
                }
                continuation.onTermination = { _ in task.cancel() }
            }
        }
    )
}

extension DependencyValues {
    var timerClient: TimerClient {
        get { self[TimerClient.self] }
        set { self[TimerClient.self] = newValue }
    }
}
