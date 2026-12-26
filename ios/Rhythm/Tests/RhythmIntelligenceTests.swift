import Foundation
import XCTest
@testable import Rhythm

final class RhythmIntelligenceTests: XCTestCase {
    func testSparseHistoryAndMedian() {
        let now = Date(timeIntervalSince1970: 2_000_000)
        let observations = [15, 25, 45, 60, 90].map { FocusObservation(startedAt: now, seconds: $0 * 60, recovered: false) }
        XCTAssertNil(RhythmIntelligence(observations: Array(observations.prefix(4))).medianMinutes)
        XCTAssertEqual(RhythmIntelligence(observations: observations).medianMinutes, 45)
        XCTAssertEqual(RhythmIntelligence(observations: observations).days(7, now: now).last?.seconds, 235 * 60)
    }
    func testSuggestionRespectsAvailableTime() {
        XCTAssertEqual(RhythmIntelligence.suggest(available: 40, lowEnergy: true, preferred: 90), 25)
        XCTAssertEqual(RhythmIntelligence.suggest(available: 40, lowEnergy: false, preferred: 90), 40)
    }
    func testOriginalInstrumentalWAV() {
        let data = SoundscapeWave.make(.ember)
        XCTAssertEqual(data.count, 44 + 22_050 * 32 * 2)
        XCTAssertNotEqual(data, SoundscapeWave.make(.stillwater))
        XCTAssertEqual(String(data: data.prefix(4), encoding: .ascii), "RIFF")
    }
}
