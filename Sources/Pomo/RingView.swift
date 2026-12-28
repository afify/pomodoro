import PomoCore
import SwiftUI

/// The popover: a large ring that empties as the session runs.
struct RingView: View {
    @ObservedObject var session: Session
    @ObservedObject var store: HistoryStore
    @ObservedObject var settings: Settings
    let openHistory: () -> Void
    let openSettings: () -> Void

    var body: some View {
        VStack(spacing: 14) {
            ZStack {
                Ring(remaining: session.remaining, tint: session.tint, width: 10)
                VStack(spacing: 4) {
                    Text(session.time)
                        .font(.system(size: 54, weight: .semibold).monospacedDigit())
                        .tracking(-1)
                        .foregroundStyle(.white)
                    Text(session.isPaused ? "\(session.status), paused" : session.status)
                        .font(.system(size: 14))
                        .foregroundStyle(.white.opacity(0.85))
                }
                .accessibilityElement(children: .combine)
                if session.isFocus { names.offset(y: 62) }
            }
            .frame(width: 204, height: 204)
            .padding(8)

            QuoteCard(quote: session.quote, tint: session.tint, look: settings.look)
                .frame(width: 244, height: 112) // fixed, so the popover never changes size

            HStack(spacing: 18) {
                round("arrow.counterclockwise", "Reset", session.reset)
                Button(action: session.toggle) {
                    Text(session.action)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(Theme.ground)
                        .frame(width: 104, height: 48)
                        .background(session.tint, in: Capsule())
                        .contentShape(Capsule())
                }
                .keyboardShortcut(.space, modifiers: [])
                round("forward.end.fill", "Skip", session.skip)
            }
            .buttonStyle(Press())
        }
        .padding(EdgeInsets(top: 24, leading: 20, bottom: 20, trailing: 20))
        .frame(width: 280)
        .modifier(Panel(look: settings.look, tint: session.tint))
        .overlay(alignment: .topLeading) { corner("chart.bar.fill", "History", "y", openHistory) }
        .overlay(alignment: .topTrailing) { corner("gearshape.fill", "Settings", ",", openSettings) }
    }

    /// What this session is for.
    private var names: some View {
        Menu {
            Picker("Session name", selection: $store.current) {
                ForEach(store.active) { Text(store.title($0.id)).tag($0.id) }
            }
            .pickerStyle(.inline)
            .labelsHidden()
            Divider()
            Button("Edit names…", action: openSettings)
        } label: {
            HStack(spacing: 6) {
                Circle().fill(store.color(store.current)).frame(width: 8, height: 8)
                Text(store.title(store.current)).font(.system(size: 13, weight: .medium)).lineLimit(1)
                Image(systemName: "chevron.down").font(.system(size: 9, weight: .bold)).foregroundStyle(.white.opacity(0.85))
            }
            .foregroundStyle(.white)
            .padding(.horizontal, 10)
            .frame(maxWidth: 120)
            .frame(height: 26)
            .background(.white.opacity(0.14), in: Capsule())
            .fixedSize()
        }
        .menuStyle(.button)
        .menuIndicator(.hidden)
        .buttonStyle(Press())
        .accessibilityLabel("Session name, \(store.title(store.current))")
    }

    private func corner(
        _ symbol: String, _ name: String, _ key: KeyEquivalent, _ action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 14))
                .foregroundStyle(.white.opacity(0.85))
                .frame(width: 32, height: 32)
        }
        .buttonStyle(Press())
        .keyboardShortcut(key)
        .padding(8)
        .help(name)
        .accessibilityLabel(name)
    }

    private func round(_ symbol: String, _ name: String, _ action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(.white)
                .frame(width: 44, height: 44)
                .background(.white.opacity(0.14), in: Circle())
                .contentShape(Circle())
        }
        .help(name)
        .accessibilityLabel(name)
    }
}
