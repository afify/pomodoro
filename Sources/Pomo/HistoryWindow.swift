import AppKit
import SwiftUI

@MainActor
final class HistoryWindow {
    private let window: NSWindow
    private let model: HistoryModel

    init(store: HistoryStore) {
        model = HistoryModel(store: store)
        let host = NSHostingController(rootView: HistoryView(store: store, model: model))
        host.sizingOptions = [.minSize]
        window = NSWindow(contentViewController: host)
        window.title = "Pomo History"
        window.styleMask = [.titled, .closable, .miniaturizable, .resizable]
        window.titlebarAppearsTransparent = true
        window.appearance = NSAppearance(named: .darkAqua)
        window.backgroundColor = NSColor(Theme.ground)
        window.isReleasedWhenClosed = false
        window.setContentSize(NSSize(width: 720, height: 800))
        window.center()
    }

    func show() {
        model.refresh()
        NSApp.activate(ignoringOtherApps: true)
        window.makeKeyAndOrderFront(nil)
    }
}
