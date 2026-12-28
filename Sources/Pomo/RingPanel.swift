import AppKit
import SwiftUI

/// A borderless window that hangs under the menu bar item and closes when you
/// click elsewhere or press Escape.
@MainActor
final class RingPanel: NSPanel {
    private let session: Session
    private var outsideClicks: Any?
    private var closedAt = Date.distantPast

    init(session: Session, store: HistoryStore, settings: Settings, openHistory: @escaping () -> Void, openSettings: @escaping () -> Void) {
        self.session = session
        super.init(contentRect: .zero, styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: true)
        let host = NSHostingView(rootView: RingView(
            session: session, store: store, settings: settings, openHistory: openHistory, openSettings: openSettings))
        contentView = host
        setContentSize(host.fittingSize)
        isOpaque = false
        backgroundColor = .clear
        hasShadow = true
        level = .popUpMenu
        collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        isReleasedWhenClosed = false
    }

    override var canBecomeKey: Bool { true }

    override func cancelOperation(_ sender: Any?) { hide() }

    override func resignKey() {
        super.resignKey()
        hide()
    }

    func toggle(under button: NSStatusBarButton) {
        // Clicking the item while open first closes the panel as an outside
        // click. Without this check the same click would open it again.
        if isVisible || Date.now.timeIntervalSince(closedAt) < 0.25 {
            hide()
            return
        }
        guard let bar = button.window else { return }
        session.pickQuote()
        let anchor = bar.convertToScreen(button.convert(button.bounds, to: nil))
        var x = anchor.midX - frame.width / 2
        if let screen = bar.screen ?? NSScreen.main {
            x = min(max(x, screen.visibleFrame.minX + 8), screen.visibleFrame.maxX - frame.width - 8)
        }
        setFrameOrigin(NSPoint(x: x, y: anchor.minY - frame.height - 6))
        makeKeyAndOrderFront(nil)
        invalidateShadow()
        outsideClicks = NSEvent.addGlobalMonitorForEvents(matching: [.leftMouseDown, .rightMouseDown]) { [weak self] _ in
            MainActor.assumeIsolated { self?.hide() }
        }
    }

    func hide() {
        if let outsideClicks { NSEvent.removeMonitor(outsideClicks) }
        outsideClicks = nil
        guard isVisible else { return }
        closedAt = .now
        orderOut(nil)
    }
}
