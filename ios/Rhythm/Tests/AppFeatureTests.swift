import ComposableArchitecture
import XCTest
@testable import Rhythm

@MainActor
final class AppFeatureTests: XCTestCase {
    private func finishedState() -> AppFeature.State {
        var initial = AppFeature.State()
        let start = Date(timeIntervalSince1970: 1000)
        var snapshot = FocusSessionSnapshot(now: start, duration: 60)
        snapshot.finish(at: start.addingTimeInterval(15), early: true)
        initial.timer.session = snapshot
        initial.showRitual = true
        initial.currentCycleId = snapshot.id
        return initial
    }

    func testLocalSaveUsesActualDurationAndClearsPendingSession() async {
        let initial = finishedState()
        let store = TestStore(initialState: initial) { AppFeature() } withDependencies: {
            $0.dataClient.saveFocusRecord = { snapshot, recovery, _, _, _ in
                XCTAssertEqual(snapshot.elapsedSeconds, 15)
                XCTAssertFalse(recovery)
            }
            $0.dataClient.fetchRecentCycles = { _ in [] }
            $0.dataClient.fetchAllFocusDates = { [] }
            $0.notificationClient.cancelRitualReminder = {}
        }
        store.exhaustivity = .off
        await store.send(.ritual(.completed))
        await store.receive(\.cycleSaved)
        await store.finish()
        XCTAssertFalse(store.state.showRitual)
        XCTAssertNil(store.state.timer.session)
    }

    func testSaveFailureKeepsPendingSessionForRetry() async {
        struct SaveError: Error {}
        let initial = finishedState()
        let store = TestStore(initialState: initial) { AppFeature() } withDependencies: {
            $0.dataClient.saveFocusRecord = { _, _, _, _, _ in throw SaveError() }
        }
        store.exhaustivity = .off
        await store.send(.ritual(.completed))
        await store.receive(\.saveFailed)
        XCTAssertNotNil(store.state.errorMessage)
        XCTAssertEqual(store.state.timer.session, initial.timer.session)
        XCTAssertTrue(store.state.showRitual)
        XCTAssertFalse(store.state.isSaving)
    }

    func testFreeDailyLimitNeverInterruptsCore() async {
        var initial = AppFeature.State()
        initial.cyclesCompletedToday = 100
        let store = TestStore(initialState: initial) { AppFeature() } withDependencies: {
            $0.notificationClient.scheduleRitualReminder = { _ in }
            $0.timerClient.start = { _ in AsyncStream { $0.finish() } }
        }
        store.exhaustivity = .off
        await store.send(.startCycleRequested)
        await store.receive(\.timer)
        await store.finish()
        XCTAssertNil(store.state.paywall)
        XCTAssertTrue(store.state.timer.isRunning)
    }
}
