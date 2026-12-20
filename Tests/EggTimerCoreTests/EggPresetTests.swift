import XCTest
@testable import EggTimerCore

final class EggPresetTests: XCTestCase {
    func testPresetDurationsMatchSpecification() {
        XCTAssertEqual(EggPreset.soft.durationSeconds, 360)
        XCTAssertEqual(EggPreset.soft.durationMinutes, 6)
        XCTAssertEqual(EggPreset.soft.subtitle, "runny & golden")

        XCTAssertEqual(EggPreset.medium.durationSeconds, 480)
        XCTAssertEqual(EggPreset.medium.durationMinutes, 8)
        XCTAssertEqual(EggPreset.medium.subtitle, "jammy centre")

        XCTAssertEqual(EggPreset.hard.durationSeconds, 660)
        XCTAssertEqual(EggPreset.hard.durationMinutes, 11)
        XCTAssertEqual(EggPreset.hard.subtitle, "firm all the way")
    }

    func testIceBathDurationIsTwoMinutes() {
        XCTAssertEqual(EggPreset.iceBathDurationSeconds, 120)
    }

    func testAllCasesOrder() {
        XCTAssertEqual(EggPreset.allCases, [.soft, .medium, .hard])
    }
}
