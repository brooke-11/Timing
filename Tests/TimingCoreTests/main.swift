import Foundation
import TimingCore

private var failures = 0
private let origin = Date(timeIntervalSince1970: 1_000)

private func expectEqual<Value: Equatable>(
    _ actual: Value,
    _ expected: Value,
    _ name: String
) {
    guard actual == expected else {
        failures += 1
        print("FAIL \(name): expected \(expected), got \(actual)")
        return
    }
    print("PASS \(name)")
}

private func testStoppedSnapshotShowsFullWorkDuration() {
    var timer = CycleTimer()
    expectEqual(
        timer.snapshot(at: origin),
        CycleSnapshot(
            mode: .stopped,
            phase: nil,
            remainingSeconds: 2_700
        ),
        "stopped snapshot shows 45:00"
    )
}

private func testStartBeginsWorkPhase() {
    var timer = CycleTimer()
    timer.start(at: origin)
    expectEqual(
        timer.snapshot(at: origin),
        CycleSnapshot(
            mode: .running,
            phase: .work,
            remainingSeconds: 2_700
        ),
        "start begins work"
    )
}

private func testWorkDeadlineBeginsRest() {
    var timer = CycleTimer()
    timer.start(at: origin)
    expectEqual(
        timer.snapshot(at: origin.addingTimeInterval(2_700)),
        CycleSnapshot(
            mode: .running,
            phase: .rest,
            remainingSeconds: 900
        ),
        "work deadline begins rest"
    )
}

private func testRestDeadlineBeginsNextWorkPhase() {
    var timer = CycleTimer()
    timer.start(at: origin)
    expectEqual(
        timer.snapshot(at: origin.addingTimeInterval(3_600)),
        CycleSnapshot(
            mode: .running,
            phase: .work,
            remainingSeconds: 2_700
        ),
        "rest deadline begins next work"
    )
}

private func testSleepAcrossSeveralPhasesFindsCurrentPhase() {
    var timer = CycleTimer()
    timer.start(at: origin)
    expectEqual(
        timer.snapshot(at: origin.addingTimeInterval(7_300)),
        CycleSnapshot(
            mode: .running,
            phase: .work,
            remainingSeconds: 2_600
        ),
        "wake catches up across phases"
    )
}

private func testPauseFreezesAndResumeContinues() {
    var timer = CycleTimer()
    timer.start(at: origin)
    timer.pause(at: origin.addingTimeInterval(60))
    expectEqual(
        timer.snapshot(at: origin.addingTimeInterval(1_000)),
        CycleSnapshot(
            mode: .paused,
            phase: .work,
            remainingSeconds: 2_640
        ),
        "pause freezes remaining time"
    )

    timer.resume(at: origin.addingTimeInterval(1_000))
    expectEqual(
        timer.snapshot(at: origin.addingTimeInterval(1_010)),
        CycleSnapshot(
            mode: .running,
            phase: .work,
            remainingSeconds: 2_630
        ),
        "resume continues remaining time"
    )
}

private func testStopReturnsToInitialDisplay() {
    var timer = CycleTimer()
    timer.start(at: origin)
    timer.stop()
    expectEqual(
        timer.snapshot(at: origin),
        CycleSnapshot(
            mode: .stopped,
            phase: nil,
            remainingSeconds: 2_700
        ),
        "stop restores 45:00"
    )
}

private func testFormatsMinutesAndSeconds() {
    expectEqual(TimeTextFormatter.string(seconds: 2_700), "45:00", "format 45:00")
    expectEqual(TimeTextFormatter.string(seconds: 2_304), "38:24", "format 38:24")
    expectEqual(TimeTextFormatter.string(seconds: 5), "00:05", "format 00:05")
    expectEqual(TimeTextFormatter.string(seconds: -1), "00:00", "clamp negative time")
}

private func testWorkBoundaryOnBothSides() {
    var timer = CycleTimer()
    timer.start(at: origin)

    expectEqual(
        timer.snapshot(at: origin.addingTimeInterval(2_699)),
        CycleSnapshot(mode: .running, phase: .work, remainingSeconds: 1),
        "one second before work boundary"
    )
    expectEqual(
        timer.snapshot(at: origin.addingTimeInterval(2_700)),
        CycleSnapshot(mode: .running, phase: .rest, remainingSeconds: 900),
        "exact work boundary"
    )
    expectEqual(
        timer.snapshot(at: origin.addingTimeInterval(2_701)),
        CycleSnapshot(mode: .running, phase: .rest, remainingSeconds: 899),
        "one second after work boundary"
    )
}

private func testRestBoundaryOnBothSides() {
    var timer = CycleTimer()
    timer.start(at: origin)

    expectEqual(
        timer.snapshot(at: origin.addingTimeInterval(3_599)),
        CycleSnapshot(mode: .running, phase: .rest, remainingSeconds: 1),
        "one second before rest boundary"
    )
    expectEqual(
        timer.snapshot(at: origin.addingTimeInterval(3_600)),
        CycleSnapshot(mode: .running, phase: .work, remainingSeconds: 2_700),
        "exact rest boundary"
    )
    expectEqual(
        timer.snapshot(at: origin.addingTimeInterval(3_601)),
        CycleSnapshot(mode: .running, phase: .work, remainingSeconds: 2_699),
        "one second after rest boundary"
    )
}

private func testRepeatedStartDoesNotReplaceDeadline() {
    var timer = CycleTimer()
    timer.start(at: origin)
    timer.start(at: origin.addingTimeInterval(60))

    expectEqual(
        timer.snapshot(at: origin.addingTimeInterval(60)),
        CycleSnapshot(mode: .running, phase: .work, remainingSeconds: 2_640),
        "repeated start keeps original deadline"
    )
}

private func testRestartAlwaysBeginsFullWorkPhase() {
    var timer = CycleTimer()
    timer.start(at: origin)
    timer.restart(at: origin.addingTimeInterval(300))

    expectEqual(
        timer.snapshot(at: origin.addingTimeInterval(300)),
        CycleSnapshot(mode: .running, phase: .work, remainingSeconds: 2_700),
        "restart begins full work phase"
    )
}

private func testPauseAtWorkDeadlineFreezesRest() {
    var timer = CycleTimer()
    timer.start(at: origin)
    timer.pause(at: origin.addingTimeInterval(2_700))

    expectEqual(
        timer.snapshot(at: origin.addingTimeInterval(9_000)),
        CycleSnapshot(mode: .paused, phase: .rest, remainingSeconds: 900),
        "pause at work deadline freezes rest"
    )
}

@MainActor
private func testControllerToggleSequence() {
    var now = origin
    let controller = TimerController(
        now: { now },
        startsTicker: false
    )

    controller.toggle()
    expectEqual(controller.snapshot.mode, .running, "toggle starts timer")

    now = now.addingTimeInterval(60)
    controller.toggle()
    expectEqual(controller.snapshot.mode, .paused, "toggle pauses timer")
    expectEqual(
        controller.snapshot.remainingSeconds,
        2_640,
        "controller pause keeps remaining time"
    )

    now = now.addingTimeInterval(100)
    controller.toggle()
    expectEqual(controller.snapshot.mode, .running, "toggle resumes timer")
    expectEqual(
        controller.snapshot.remainingSeconds,
        2_640,
        "controller resume starts from paused value"
    )

    controller.stop()
    expectEqual(controller.snapshot.mode, .stopped, "controller stop resets mode")
    expectEqual(
        controller.snapshot.remainingSeconds,
        2_700,
        "controller stop restores 45:00"
    )
}

@MainActor
private func testControllerAcceptsShortQACycle() {
    var now = origin
    let controller = TimerController(
        timer: CycleTimer(workDuration: 2, restDuration: 3),
        now: { now },
        startsTicker: false
    )

    controller.toggle()
    now = now.addingTimeInterval(2)
    controller.refresh()

    expectEqual(controller.snapshot.phase, .rest, "QA cycle reaches rest")
    expectEqual(
        controller.snapshot.remainingSeconds,
        3,
        "QA cycle uses custom rest duration"
    )
}

testStoppedSnapshotShowsFullWorkDuration()
testStartBeginsWorkPhase()
testWorkDeadlineBeginsRest()
testRestDeadlineBeginsNextWorkPhase()
testSleepAcrossSeveralPhasesFindsCurrentPhase()
testPauseFreezesAndResumeContinues()
testStopReturnsToInitialDisplay()
testFormatsMinutesAndSeconds()
testWorkBoundaryOnBothSides()
testRestBoundaryOnBothSides()
testRepeatedStartDoesNotReplaceDeadline()
testRestartAlwaysBeginsFullWorkPhase()
testPauseAtWorkDeadlineFreezesRest()
MainActor.assumeIsolated {
    testControllerToggleSequence()
    testControllerAcceptsShortQACycle()
}

guard failures == 0 else {
    print("\(failures) assertion(s) failed")
    exit(1)
}

print("All timer-core assertions passed")
