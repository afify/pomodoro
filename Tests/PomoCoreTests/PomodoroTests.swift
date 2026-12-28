import Foundation
import Testing
@testable import PomoCore

private let t0 = Date(timeIntervalSinceReferenceDate: 0)
private func after(_ minutes: Double) -> Date { t0.addingTimeInterval(minutes * 60) }

@Test func startsReadyAndCountsDown() {
    var p = Pomodoro()
    #expect(p.state == .ready)
    #expect(p.clock(at: t0) == "25:00")
    p.toggle(at: t0)
    #expect(p.clock(at: after(10)) == "15:00")
    #expect(abs(p.progress(at: after(10)) - 0.4) < 1e-9)
}

@Test func pauseHoldsTimeAndResumeContinues() {
    var p = Pomodoro()
    p.toggle(at: t0)
    p.toggle(at: after(10))
    #expect(p.clock(at: after(60)) == "15:00")
    p.toggle(at: after(60))
    #expect(p.clock(at: after(65)) == "10:00")
}

@Test func breakStartsItselfAndFocusWaits() {
    var p = Pomodoro()
    p.toggle(at: t0)
    let early = p.tick(at: after(24.9))
    #expect(!early)
    let focusEnded = p.tick(at: after(25))
    #expect(focusEnded)
    #expect(p.phase == .shortBreak)
    #expect(p.isRunning)
    let breakEnded = p.tick(at: after(30))
    #expect(breakEnded)
    #expect(p.phase == .focus)
    #expect(p.round == 2)
    #expect(p.state == .ready)
    let waiting = p.tick(at: after(500))
    #expect(!waiting)
}

@Test func sleepingPastTheEndGivesAFullBreakOnWake() {
    var p = Pomodoro()
    p.toggle(at: t0)
    let ended = p.tick(at: after(300))
    #expect(ended)
    #expect(p.phase == .shortBreak)
    #expect(p.clock(at: after(300)) == "05:00")
}

@Test func longBreakComesAfterTheLastRoundThenTheCycleRestarts() {
    var p = Pomodoro()
    for _ in 1..<4 {
        p.skip(at: t0)
        #expect(p.phase == .shortBreak)
        p.skip(at: t0)
    }
    #expect(p.round == 4)
    p.skip(at: t0)
    #expect(p.phase == .longBreak)
    p.skip(at: t0)
    #expect(p.phase == .focus)
    #expect(p.round == 1)
}

@Test func resetRewindsTheSessionThenTheCycle() {
    var p = Pomodoro()
    p.skip(at: t0)
    p.skip(at: t0)
    p.toggle(at: t0)
    p.reset()
    #expect(p.state == .ready)
    #expect(p.round == 2)
    p.reset()
    #expect(p.round == 1)
}

@Test func planChangesLeaveTheRunningSessionAlone() {
    var p = Pomodoro()
    p.toggle(at: t0)
    p.plan.focus = 50
    #expect(p.clock(at: after(5)) == "20:00")
    #expect(abs(p.progress(at: after(5)) - 0.2) < 1e-9)
    p.reset()
    #expect(p.clock(at: after(5)) == "50:00")
}

@Test func fewerRoundsMidCycleStillReachesALongBreak() {
    var p = Pomodoro()
    for _ in 1..<4 { p.skip(at: t0); p.skip(at: t0) }
    p.plan.rounds = 2
    p.skip(at: t0)
    #expect(p.phase == .longBreak)
}
