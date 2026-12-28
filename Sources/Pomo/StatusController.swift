import AppKit
import Combine

/// The menu bar item. Click for the ring, right-click for a short menu.
@MainActor
final class StatusController: NSObject {
    private let session: Session
    private let settings: Settings
    private let store: HistoryStore
    private let login: LoginItem
    private let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
    private let menu = NSMenu()
    private lazy var panel = RingPanel(
        session: session, store: store, settings: settings,
        openHistory: { [weak self] in self?.openHistory() },
        openSettings: { [weak self] in self?.openSettings() })
    private lazy var message = MessagePanel(session: session, settings: settings)
    private lazy var historyWindow = HistoryWindow(store: store)
    private lazy var settingsWindow = SettingsWindow(settings: settings, store: store, login: login)
    private var changes: AnyCancellable?

    init(session: Session, settings: Settings, store: HistoryStore, login: LoginItem) {
        self.session = session
        self.settings = settings
        self.store = store
        self.login = login
        super.init()
        for entry in [
            NSMenuItem(title: "History…", action: #selector(openHistory), keyEquivalent: "y"),
            NSMenuItem(title: "Settings…", action: #selector(openSettings), keyEquivalent: ","),
            NSMenuItem(title: "Quit Pomo", action: #selector(quit), keyEquivalent: "q"),
        ] {
            entry.target = self
            menu.addItem(entry)
        }
        session.onEnd = { [weak self] in self?.showMessage() }
        session.onAction = { [weak self] in self?.message.hide() }
        guard let button = item.button else { return }
        button.target = self
        button.action = #selector(click)
        button.sendAction(on: [.leftMouseUp, .rightMouseUp])
        // objectWillChange comes before the change, so draw on the next turn.
        changes = session.objectWillChange.receive(on: RunLoop.main).sink { [weak self] _ in self?.draw() }
        draw()
    }

    @objc private func click() {
        guard let button = item.button else { return }
        let event = NSApp.currentEvent
        if event?.type == .rightMouseUp || event?.modifierFlags.contains(.control) == true {
            panel.hide()
            // The menu is attached only for this click, so a left click still opens the ring.
            item.menu = menu
            button.performClick(nil)
            item.menu = nil
        } else {
            message.hide()
            panel.toggle(under: button)
        }
    }

    private func showMessage() {
        // The open popover already shows it all.
        guard settings.notify, !panel.isVisible else { return }
        message.show(on: item.button?.window?.screen)
    }

    @objc private func openHistory() {
        panel.hide()
        historyWindow.show()
    }

    @objc private func openSettings() {
        panel.hide()
        settingsWindow.show()
    }

    @objc private func quit() { NSApp.terminate(nil) }

    private func draw() {
        guard let button = item.button else { return }
        button.image = RingIcon.image(
            remaining: session.remaining, working: session.isWorking, paused: session.isPaused)
        button.toolTip = "\(session.time), \(session.status)"
        button.setAccessibilityLabel("Pomo, \(session.status), \(session.time) left")
    }
}
