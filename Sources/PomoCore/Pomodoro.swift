import Foundation

public enum Phase: Equatable, Sendable {
    case focus, shortBreak, longBreak
}

/// Session lengths in minutes, and how many focus rounds make a cycle.
public struct Plan: Codable, Equatable, Sendable {
    public var focus = 25
    public var shortBreak = 5
    public var longBreak = 15
    public var rounds = 4

    public init() {}

    public func seconds(_ phase: Phase) -> TimeInterval {
        switch phase {
        case .focus: TimeInterval(focus * 60)
        case .shortBreak: TimeInterval(shortBreak * 60)
        case .longBreak: TimeInterval(longBreak * 60)
        }
    }
}

/// The timer. It holds an end date rather than a count, so it can't drift and
/// stays right across sleep. Every method takes `now`, which keeps it testable.
public struct Pomodoro: Equatable, Sendable {
    public enum State: Equatable, Sendable {
        case ready
        case running(until: Date, total: TimeInterval)
        case paused(left: TimeInterval, total: TimeInterval)
    }

    /// Changing this affects the next session, not one already under way.
    public var plan: Plan
    public private(set) var phase = Phase.focus
    public private(set) var round = 1
    public private(set) var state = State.ready

    public init(plan: Plan = Plan()) {
        self.plan = plan
    }

    public var isRunning: Bool {
        if case .running = state { true } else { false }
    }

    public func left(at now: Date) -> TimeInterval {
        switch state {
        case .ready: plan.seconds(phase)
        case .running(let until, _): max(0, until.timeIntervalSince(now))
        case .paused(let left, _): left
        }
    }

    /// How much of the session is done, from 0 to 1.
    public func progress(at now: Date) -> Double {
        switch state {
        case .ready: 0
        case .running(_, let total), .paused(_, let total):
            min(1, max(0, 1 - left(at: now) / total))
        }
    }

    public func clock(at now: Date) -> String {
        let seconds = Int(left(at: now).rounded(.up))
        return String(format: "%02d:%02d", seconds / 60, seconds % 60)
    }

    /// Start, pause or resume.
    public mutating func toggle(at now: Date) {
        switch state {
        case .ready:
            start(at: now)
        case .running(_, let total):
            state = .paused(left: left(at: now), total: total)
        case .paused(let left, let total):
            state = .running(until: now.addingTimeInterval(left), total: total)
        }
    }

    /// Moves to the next session. Breaks start by themselves; focus waits.
    public mutating func skip(at now: Date) {
        switch phase {
        case .focus:
            phase = round >= plan.rounds ? .longBreak : .shortBreak
            start(at: now)
        case .shortBreak:
            phase = .focus
            round += 1
            state = .ready
        case .longBreak:
            restart()
        }
    }

    /// Rewinds the current session. If it is already rewound, restarts the cycle.
    public mutating func reset() {
        if state == .ready { restart() } else { state = .ready }
    }

    /// Returns true when the session has just ended and the next one is in place.
    public mutating func tick(at now: Date) -> Bool {
        guard case .running(let until, _) = state, now >= until else { return false }
        skip(at: now)
        return true
    }

    private mutating func start(at now: Date) {
        let total = plan.seconds(phase)
        state = .running(until: now.addingTimeInterval(total), total: total)
    }

    private mutating func restart() {
        phase = .focus
        round = 1
        state = .ready
    }
}
