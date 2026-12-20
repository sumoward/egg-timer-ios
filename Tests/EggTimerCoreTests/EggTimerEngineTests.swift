import XCTest
@testable import EggTimerCore

final class EggTimerEngineTests: XCTestCase {
    private let baseTime = Date(timeIntervalSince1970: 1_700_000_000)

    func testInitialStateIsIdleWithSoftPreset() {
        let engine = EggTimerEngine()
        let snap = engine.snapshot(at: baseTime)

        XCTAssertEqual(snap.preset, .soft)
        XCTAssertEqual(snap.phase, .cooking)
        XCTAssertEqual(snap.status, .idle)
        XCTAssertEqual(snap.remainingSeconds, 360)
        XCTAssertEqual(snap.formattedRemaining, "06:00")
        XCTAssertEqual(snap.progress, 0)
        XCTAssertNil(snap.deadline)
        XCTAssertFalse(snap.canStartIceBath)
        XCTAssertFalse(snap.isActive)
    }

    func testSelectPresetUpdatesIdleDurationAndIsBlockedWhileRunning() {
        var engine = EggTimerEngine()
        XCTAssertTrue(engine.selectPreset(.hard))
        XCTAssertEqual(engine.remainingSeconds(at: baseTime), 660)

        XCTAssertTrue(engine.startCooking(now: baseTime))
        XCTAssertFalse(engine.selectPreset(.medium))
        XCTAssertEqual(engine.preset, .hard)

        XCTAssertTrue(engine.pause(now: baseTime.addingTimeInterval(10)))
        XCTAssertFalse(engine.selectPreset(.soft))
        XCTAssertEqual(engine.preset, .hard)
    }

    func testDeadlineMathDoesNotDriftAcrossIrregularTicks() {
        var engine = EggTimerEngine(preset: .medium)
        XCTAssertTrue(engine.startCooking(now: baseTime))
        XCTAssertEqual(engine.deadline, baseTime.addingTimeInterval(480))

        // Simulate app being suspended for 200.5 seconds with no intermediate ticks.
        let later = baseTime.addingTimeInterval(200.5)
        XCTAssertEqual(engine.tick(now: later), .none)
        XCTAssertEqual(engine.remainingSeconds(at: later), 279.5, accuracy: 0.0001)

        let snap = engine.snapshot(at: later)
        XCTAssertEqual(snap.formattedRemaining, "04:40")
        XCTAssertEqual(snap.progress, 200.5 / 480.0, accuracy: 0.0001)
    }

    func testPauseAndResumePreservesExactRemainingTime() {
        var engine = EggTimerEngine(preset: .soft)
        XCTAssertTrue(engine.startCooking(now: baseTime))

        let pauseTime = baseTime.addingTimeInterval(90.25)
        XCTAssertTrue(engine.pause(now: pauseTime))
        XCTAssertEqual(engine.status, .paused)
        XCTAssertNil(engine.deadline)
        XCTAssertEqual(engine.remainingSeconds(at: pauseTime.addingTimeInterval(500)), 269.75, accuracy: 0.0001)

        let resumeTime = pauseTime.addingTimeInterval(600)
        XCTAssertTrue(engine.resume(now: resumeTime))
        XCTAssertEqual(engine.status, .running)
        XCTAssertEqual(
            engine.deadline?.timeIntervalSince1970 ?? 0,
            resumeTime.addingTimeInterval(269.75).timeIntervalSince1970,
            accuracy: 0.0001
        )

        let beforeFinish = resumeTime.addingTimeInterval(269.0)
        XCTAssertEqual(engine.tick(now: beforeFinish), .none)
        XCTAssertEqual(engine.remainingSeconds(at: beforeFinish), 0.75, accuracy: 0.0001)

        let afterFinish = resumeTime.addingTimeInterval(270.0)
        XCTAssertEqual(engine.tick(now: afterFinish), .cookingCompleted(preset: .soft))
        XCTAssertEqual(engine.status, .cookingComplete)
    }

    func testCookingCompletionNeverAutoStartsIceBath() {
        var engine = EggTimerEngine(preset: .soft)
        XCTAssertTrue(engine.startCooking(now: baseTime))

        let doneTime = baseTime.addingTimeInterval(360)
        let event = engine.tick(now: doneTime)
        XCTAssertEqual(event, .cookingCompleted(preset: .soft))
        XCTAssertEqual(engine.status, .cookingComplete)
        XCTAssertEqual(engine.phase, .cooking)
        XCTAssertNil(engine.deadline)
        XCTAssertTrue(engine.snapshot(at: doneTime).canStartIceBath)

        // Repeated ticks well after cooking finishes must remain in cookingComplete.
        let muchLater = doneTime.addingTimeInterval(300)
        XCTAssertEqual(engine.tick(now: muchLater), .none)
        XCTAssertEqual(engine.status, .cookingComplete)
        XCTAssertEqual(engine.phase, .cooking)
    }

    func testIceBathMustBeExplicitlyStartedAfterCookingCompletes() {
        var engine = EggTimerEngine(preset: .hard)
        // Cannot start ice bath while idle.
        XCTAssertFalse(engine.startIceBath(now: baseTime))

        XCTAssertTrue(engine.startCooking(now: baseTime))
        // Cannot start ice bath while cooking.
        XCTAssertFalse(engine.startIceBath(now: baseTime.addingTimeInterval(10)))

        let cookingDone = baseTime.addingTimeInterval(660)
        XCTAssertEqual(engine.tick(now: cookingDone), .cookingCompleted(preset: .hard))

        // User starts the 2-minute ice bath 15 seconds later.
        let iceStart = cookingDone.addingTimeInterval(15)
        XCTAssertTrue(engine.startIceBath(now: iceStart))
        XCTAssertEqual(engine.phase, .iceBath)
        XCTAssertEqual(engine.status, .running)
        XCTAssertEqual(engine.totalDuration, 120)
        XCTAssertEqual(engine.deadline, iceStart.addingTimeInterval(120))

        let iceMid = iceStart.addingTimeInterval(45)
        XCTAssertEqual(engine.remainingSeconds(at: iceMid), 75, accuracy: 0.0001)
        XCTAssertEqual(engine.snapshot(at: iceMid).formattedRemaining, "01:15")

        let iceDone = iceStart.addingTimeInterval(120)
        XCTAssertEqual(engine.tick(now: iceDone), .iceBathCompleted(preset: .hard))
        XCTAssertEqual(engine.status, .allDone)
        XCTAssertEqual(engine.snapshot(at: iceDone).progress, 1)
    }

    func testResetReturnsToIdleWithSelectedPreset() {
        var engine = EggTimerEngine(preset: .medium)
        XCTAssertTrue(engine.startCooking(now: baseTime))
        engine.reset()

        let snap = engine.snapshot(at: baseTime)
        XCTAssertEqual(snap.preset, .medium)
        XCTAssertEqual(snap.phase, .cooking)
        XCTAssertEqual(snap.status, .idle)
        XCTAssertEqual(snap.remainingSeconds, 480)
        XCTAssertNil(snap.deadline)
    }

    func testPauseAtOrAfterDeadlineCompletesInsteadOfStalling() {
        var engine = EggTimerEngine(preset: .soft)
        XCTAssertTrue(engine.startCooking(now: baseTime))
        XCTAssertFalse(engine.pause(now: baseTime.addingTimeInterval(361)))
        XCTAssertEqual(engine.status, .cookingComplete)
    }

    func testCodableRoundTripPreservesRunningDeadlineAcrossRelaunch() throws {
        var engine = EggTimerEngine(preset: .medium)
        XCTAssertTrue(engine.startCooking(now: baseTime))

        let data = try JSONEncoder().encode(engine)
        var restored = try JSONDecoder().decode(EggTimerEngine.self, from: data)
        XCTAssertEqual(restored, engine)

        let afterDeadline = baseTime.addingTimeInterval(490)
        XCTAssertEqual(restored.tick(now: afterDeadline), .cookingCompleted(preset: .medium))
        XCTAssertEqual(restored.status, .cookingComplete)
        XCTAssertTrue(restored.snapshot(at: afterDeadline).canStartIceBath)
    }
}
