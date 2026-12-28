import AppKit
import SwiftUI

/// The message that slides in at the top right when a session ends. Pomo draws
/// it itself, so it needs no permission. It never takes focus from your work.
@MainActor
final class MessagePanel: NSPanel {
    private let session: Session
    private let settings: Settings
    private var closing: Task<Void, Never>?

    init(session: Session, settings: Settings) {
        self.session = session
        self.settings = settings
        super.init(contentRect: .zero, styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: true)
        isOpaque = false
        backgroundColor = .clear
        hasShadow = true
        level = .statusBar
        collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        isReleasedWhenClosed = false
    }

    override var canBecomeKey: Bool { false }

    func show(on screen: NSScreen?) {
        guard let area = (screen ?? NSScreen.main)?.visibleFrame else { return }
        let host = ClickThroughHost(rootView: MessageView(session: session, settings: settings) { [weak self] in self?.hide() })
        contentView = host
        setContentSize(host.fittingSize)
        let end = NSPoint(x: area.maxX - frame.width - 14, y: area.maxY - frame.height - 12)
        let moves = !NSWorkspace.shared.accessibilityDisplayShouldReduceMotion
        alphaValue = moves ? 0 : 1
        setFrameOrigin(moves ? NSPoint(x: end.x + 24, y: end.y) : end)
        orderFrontRegardless()
        if moves {
            NSAnimationContext.runAnimationGroup { context in
                context.duration = 0.35
                context.timingFunction = CAMediaTimingFunction(name: .easeOut)
                animator().alphaValue = 1
                animator().setFrame(NSRect(origin: end, size: frame.size), display: true)
            }
        }
        // A break is already running, so its message leaves by itself. Focus
        // waits for you, and so does its message.
        closing?.cancel()
        closing = session.isFocus ? nil : Task { [weak self] in
            do { try await Task.sleep(for: .seconds(15)) } catch { return }
            self?.hide()
        }
    }

    func hide() {
        closing?.cancel()
        closing = nil
        orderOut(nil)
    }
}

/// Lets a button work on the first click, although the panel is never active.
private final class ClickThroughHost<Content: View>: NSHostingView<Content> {
    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }
}

/// The ring, what comes next and a quote.
struct MessageView: View {
    @ObservedObject var session: Session
    @ObservedObject var settings: Settings
    let close: () -> Void

    var body: some View {
        HStack(spacing: 18) {
            ZStack {
                Ring(remaining: session.remaining, tint: session.tint, width: 8)
                Text(session.time)
                    .font(.system(size: 24, weight: .semibold).monospacedDigit())
                    .foregroundStyle(.white)
            }
            .frame(width: 92, height: 92)

            VStack(alignment: .leading, spacing: 6) {
                Text(session.isFocus ? "Ready to focus?" : "\(session.status) time")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(.white)
                Text("\(session.quote.emoji) \(session.quote.text)")
                    .font(.system(size: 15, design: .serif)).italic()
                    .foregroundStyle(.white)
                    .fixedSize(horizontal: false, vertical: true)
                Text(session.quote.author)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.8))
                if session.isFocus { start }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(18)
        .frame(width: 350)
        .overlay(alignment: .topTrailing) { dismiss }
        .modifier(Panel(look: settings.look, tint: session.tint))
    }

    private var start: some View {
        Button(action: session.toggle) {
            Text("Start")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(Theme.ground)
                .padding(.horizontal, 18)
                .frame(height: 30)
                .background(session.tint, in: Capsule())
        }
        .buttonStyle(Press())
        .padding(.top, 4)
    }

    private var dismiss: some View {
        Button(action: close) {
            Image(systemName: "xmark")
                .font(.system(size: 10, weight: .bold))
                .foregroundStyle(.white.opacity(0.8))
                .frame(width: 32, height: 32)
                .contentShape(Rectangle())
        }
        .buttonStyle(Press())
        .padding(4)
        .help("Close")
        .accessibilityLabel("Close")
    }
}
