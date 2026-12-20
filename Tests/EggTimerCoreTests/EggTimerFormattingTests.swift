import XCTest
@testable import EggTimerCore

final class EggTimerFormattingTests: XCTestCase {
    func testFormatCountdownWholeAndFractionalSeconds() {
        XCTAssertEqual(EggTimerFormatting.formatCountdown(0), "00:00")
        XCTAssertEqual(EggTimerFormatting.formatCountdown(-5), "00:00")
        XCTAssertEqual(EggTimerFormatting.formatCountdown(0.01), "00:01")
        XCTAssertEqual(EggTimerFormatting.formatCountdown(1), "00:01")
        XCTAssertEqual(EggTimerFormatting.formatCountdown(59.2), "01:00")
        XCTAssertEqual(EggTimerFormatting.formatCountdown(120), "02:00")
        XCTAssertEqual(EggTimerFormatting.formatCountdown(360), "06:00")
        XCTAssertEqual(EggTimerFormatting.formatCountdown(480), "08:00")
        XCTAssertEqual(EggTimerFormatting.formatCountdown(660), "11:00")
    }

    func testFormatSpokenDuration() {
        XCTAssertEqual(EggTimerFormatting.formatSpokenDuration(0), "0 seconds")
        XCTAssertEqual(EggTimerFormatting.formatSpokenDuration(1), "1 second")
        XCTAssertEqual(EggTimerFormatting.formatSpokenDuration(45), "45 seconds")
        XCTAssertEqual(EggTimerFormatting.formatSpokenDuration(60), "1 minute")
        XCTAssertEqual(EggTimerFormatting.formatSpokenDuration(120), "2 minutes")
        XCTAssertEqual(EggTimerFormatting.formatSpokenDuration(61), "1 minute 1 second")
        XCTAssertEqual(EggTimerFormatting.formatSpokenDuration(95), "1 minute 35 seconds")
        XCTAssertEqual(EggTimerFormatting.formatSpokenDuration(360), "6 minutes")
    }
}
