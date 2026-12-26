import Foundation
import XCTest
@testable import Rhythm

final class CompetitiveCoreTests: XCTestCase {
    func testDeadlinePauseResumeAndEarlyFinish() throws {
        let start = Date(timeIntervalSince1970: 1000)
        var session = FocusSessionSnapshot(now: start, duration: 90)
        session.pause(at: start.addingTimeInterval(30))
        XCTAssertEqual(session.remaining(at: start.addingTimeInterval(400)), 60)
        session.resume(at: start.addingTimeInterval(400))
        session.finish(at: start.addingTimeInterval(415), early: true)
        XCTAssertEqual(session.elapsedSeconds, 45)
        XCTAssertEqual(session.phase, .finished)
        XCTAssertEqual(try JSONDecoder().decode(FocusSessionSnapshot.self, from: JSONEncoder().encode(session)), session)
    }
    func testDeadlineExpiresAndClockRollbackDoesNotExceedStoredRemaining() {
        let start = Date(timeIntervalSince1970: 1000)
        let session = FocusSessionSnapshot(now: start, duration: 60)
        XCTAssertEqual(session.remaining(at: start.addingTimeInterval(75)), 0)
        XCTAssertEqual(session.remaining(at: start.addingTimeInterval(-20)), 60)
    }
    func testProgressCountsDistinctDaysAndNeverDecaysWithInactivity() {
        let start = Date(timeIntervalSince1970: 1_700_000_000)
        let calendar = Calendar(identifier: .gregorian)
        let dates = (0..<30).compactMap { calendar.date(byAdding: .day, value: $0, to: start) }
        let rhythm = LivingRhythm(focusDates: dates + dates, calendar: calendar)
        XCTAssertEqual(rhythm.focusedDays.count, 30)
        XCTAssertEqual(rhythm.stage, "Resonance")
        XCTAssertEqual(rhythm.weekCount(now: start.addingTimeInterval(90 * 86400), calendar: calendar), 0)
        XCTAssertEqual(rhythm.stage, "Resonance")
    }
    func testSoundWaveIsDeterministicAndHasPCMHeader() {
        let rain = SoundscapeWave.make(.rain)
        XCTAssertEqual(rain, SoundscapeWave.make(.rain))
        XCTAssertNotEqual(rain, SoundscapeWave.make(.earth))
        XCTAssertEqual(String(data: rain.prefix(4), encoding: .ascii), "RIFF")
        XCTAssertEqual(rain.count, 44 + 22_050 * 8 * 2)
        XCTAssertTrue(SoundscapeWave.make(.silence).dropFirst(44).allSatisfy { $0 == 0 })
    }
}
