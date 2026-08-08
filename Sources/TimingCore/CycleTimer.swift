import Foundation

public enum CyclePhase: Equatable {
    case work
    case rest
}

public enum TimerMode: Equatable {
    case stopped
    case running
    case paused
}

public struct CycleSnapshot: Equatable {
    public let mode: TimerMode
    public let phase: CyclePhase?
    public let remainingSeconds: Int

    public init(mode: TimerMode, phase: CyclePhase?, remainingSeconds: Int) {
        self.mode = mode
        self.phase = phase
        self.remainingSeconds = remainingSeconds
    }
}

public struct CycleTimer {
    private enum State {
        case stopped
        case running(phase: CyclePhase, deadline: Date)
        case paused(phase: CyclePhase, remaining: TimeInterval)
    }

    public let workDuration: TimeInterval
    public let restDuration: TimeInterval

    private var state: State = .stopped

    public init(
        workDuration: TimeInterval = 45 * 60,
        restDuration: TimeInterval = 15 * 60
    ) {
        precondition(workDuration > 0)
        precondition(restDuration > 0)
        self.workDuration = workDuration
        self.restDuration = restDuration
    }

    public mutating func start(at now: Date) {
        guard case .stopped = state else { return }
        state = .running(phase: .work, deadline: now.addingTimeInterval(workDuration))
    }

    public mutating func restart(at now: Date) {
        state = .running(phase: .work, deadline: now.addingTimeInterval(workDuration))
    }

    public mutating func pause(at now: Date) {
        advanceIfNeeded(at: now)

        guard case let .running(phase, deadline) = state else { return }
        state = .paused(
            phase: phase,
            remaining: max(0, deadline.timeIntervalSince(now))
        )
    }

    public mutating func resume(at now: Date) {
        guard case let .paused(phase, remaining) = state else { return }
        state = .running(phase: phase, deadline: now.addingTimeInterval(remaining))
    }

    public mutating func stop() {
        state = .stopped
    }

    public mutating func snapshot(at now: Date) -> CycleSnapshot {
        advanceIfNeeded(at: now)

        switch state {
        case .stopped:
            return CycleSnapshot(
                mode: .stopped,
                phase: nil,
                remainingSeconds: Int(workDuration.rounded(.up))
            )
        case let .running(phase, deadline):
            return CycleSnapshot(
                mode: .running,
                phase: phase,
                remainingSeconds: wholeSeconds(deadline.timeIntervalSince(now))
            )
        case let .paused(phase, remaining):
            return CycleSnapshot(
                mode: .paused,
                phase: phase,
                remainingSeconds: wholeSeconds(remaining)
            )
        }
    }

    private mutating func advanceIfNeeded(at now: Date) {
        guard case let .running(initialPhase, initialDeadline) = state else { return }

        var phase = initialPhase
        var deadline = initialDeadline

        while now >= deadline {
            phase = phase == .work ? .rest : .work
            let duration = phase == .work ? workDuration : restDuration
            deadline = deadline.addingTimeInterval(duration)
        }

        state = .running(phase: phase, deadline: deadline)
    }

    private func wholeSeconds(_ interval: TimeInterval) -> Int {
        max(0, Int(interval.rounded(.up)))
    }
}
