import ComposableArchitecture
import XCTest
@testable import Rhythm

@MainActor
final class TimerFeatureTests: XCTestCase {
    func testStartRunsTicksThenFinishes() async {
        let store = TestStore(initialState: TimerFeature.State(focusDuration: 3)) { TimerFeature() } withDependencies: {
            $0.date = .constant(Date(timeIntervalSince1970: 1000))
            $0.notificationClient.scheduleRitualReminder = { _ in }
            $0.notificationClient.cancelRitualReminder = {}
            $0.timerClient.start = { _ in AsyncStream { c in c.yield(2); c.yield(1); c.yield(0); c.finish() } }
        }
        store.exhaustivity = .off
        await store.send(.startTapped)
        await store.receive(\.timerFinished)
        await store.finish()
        XCTAssertEqual(store.state.session?.phase, .finished)
        XCTAssertEqual(store.state.session?.elapsedSeconds, 3)
    }

    func testRestorePausedSessionDoesNotStartTimer() async {
        var session = FocusSessionSnapshot(now: Date(timeIntervalSince1970: 100), duration: 60)
        session.pause(at: Date(timeIntervalSince1970: 110))
        let snapshot = session
        let store = TestStore(initialState: TimerFeature.State()) { TimerFeature() } withDependencies: {
            $0.focusSessionClient.load = { snapshot }
            $0.date = .constant(Date(timeIntervalSince1970: 900))
        }
        store.exhaustivity = .off
        await store.send(.restore)
        XCTAssertTrue(store.state.isPaused)
        XCTAssertEqual(store.state.secondsRemaining, 50)
    }
}
