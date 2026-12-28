import Foundation
import PomoCore
import SwiftUI

/// The live timer: a Pomodoro, the clock that drives it and the sound it makes.
@MainActor
final class Session: ObservableObject {
    @Published private(set) var timer: Pomodoro
    @Published private(set) var now = Date.now
    @Published private(set) var quote = Quote.random(focus: true, after: nil)

    /// A session ran to its end, and the next one is in place.
    var onEnd: () -> Void = {}
    /// The user started, paused, skipped or reset.
    var onAction: () -> Void = {}

    private var quoteIsForFocus = true
    private var startedAt: Date?
    private let settings: Settings
    private let store: HistoryStore
    private var clock: Timer?
    private var activity: NSObjectProtocol?

    init(settings: Settings, store: HistoryStore) {
        self.settings = settings
        self.store = store
        timer = Pomodoro(plan: settings.plan)
        settings.onPlanChange = { [weak self] in self?.timer.plan = $0 }
    }

    // MARK: What the views show

    var time: String { timer.clock(at: now) }
    var remaining: Double { 1 - timer.progress(at: now) }
    var isFocus: Bool { timer.phase == .focus }
    var isWorking: Bool { isFocus && timer.isRunning }
    var isPaused: Bool { timer.state != .ready && !timer.isRunning }

    /// Green while you work, red while focus waits or is paused, blue on a break.
    var tint: Color { isWorking ? Theme.working : isFocus ? Theme.focus : Theme.rest }
    var action: String { timer.isRunning ? "Pause" : isPaused ? "Resume" : "Start" }

    var status: String {
        switch timer.phase {
        case .focus: "Focus \(min(timer.round, timer.plan.rounds)) of \(timer.plan.rounds)"
        case .shortBreak: "Break"
        case .longBreak: "Long break"
        }
    }

    // MARK: Actions

    func toggle() {
        if timer.state == .ready { startedAt = .now }
        timer.toggle(at: .now)
        schedule()
        onAction()
    }

    func skip() {
        timer.skip(at: .now)
        schedule()
        onAction()
    }

    func reset() {
        timer.reset()
        schedule()
        onAction()
    }

    func pickQuote() {
        quote = Quote.random(focus: isFocus, after: quote)
        quoteIsForFocus = isFocus
    }

    // MARK: Clock

    /// Fires on each whole second left, and only while a session runs.
    private func schedule() {
        now = .now
        if quoteIsForFocus != isFocus { pickQuote() } // work words don't suit a break
        clock?.invalidate()
        clock = nil
        guard case .running(let until, _) = timer.state else {
            if let activity { ProcessInfo.processInfo.endActivity(activity) }
            activity = nil
            return
        }
        if activity == nil {
            // Keeps App Nap from delaying the end of a session. The Mac can still sleep.
            activity = ProcessInfo.processInfo.beginActivity(
                options: .userInitiatedAllowingIdleSystemSleep, reason: "Pomodoro running")
        }
        let toNextSecond = until.timeIntervalSince(now).truncatingRemainder(dividingBy: 1)
        let next = Timer(fire: now.addingTimeInterval(toNextSecond), interval: 1, repeats: true) { [weak self] _ in
            MainActor.assumeIsolated { self?.tick() }
        }
        RunLoop.main.add(next, forMode: .common) // .common keeps it live while a menu is open
        clock = next
    }

    /// Saves a focus session that ran to its end. It ended when it was due, even
    /// if the Mac slept through that moment.
    private func remember(_ ended: Pomodoro) {
        guard ended.phase == .focus, case .running(let until, let total) = ended.state else { return }
        store.add(start: startedAt ?? until.addingTimeInterval(-total), end: until, minutes: Int(total / 60))
    }

    private func tick() {
        now = .now
        let ended = timer
        guard timer.tick(at: now) else { return }
        remember(ended)
        schedule()
        Chime.play(settings.chime)
        onEnd()
    }
}
