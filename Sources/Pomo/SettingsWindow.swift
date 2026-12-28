import AppKit
import PomoCore
import ServiceManagement
import SwiftUI

@MainActor
final class SettingsWindow {
    private let window: NSWindow
    private let login: LoginItem

    init(settings: Settings, store: HistoryStore, login: LoginItem) {
        self.login = login
        let view = SettingsView(settings: settings, store: store, login: login)
        window = NSWindow(contentViewController: NSHostingController(rootView: view))
        window.title = "Pomo Settings"
        window.styleMask = [.titled, .closable]
        window.isReleasedWhenClosed = false
        window.center()
    }

    func show() {
        login.refresh()
        NSApp.activate(ignoringOtherApps: true)
        window.makeKeyAndOrderFront(nil)
    }
}

struct SettingsView: View {
    @ObservedObject var settings: Settings
    @ObservedObject var store: HistoryStore
    @ObservedObject var login: LoginItem

    var body: some View {
        Form {
            Section {
                minutes("Focus", $settings.plan.focus, 1...90)
                minutes("Break", $settings.plan.shortBreak, 1...30)
                minutes("Long break", $settings.plan.longBreak, 1...60)
                Stepper(value: $settings.plan.rounds, in: 1...10) {
                    LabeledContent("Rounds before long break", value: "\(settings.plan.rounds)")
                }
            }
            Section("Theme") { LookPicker(look: $settings.look) }
            Section("Session names") {
                ForEach(store.active) { nameRow($0) }
                Button("Add name", action: store.addName).disabled(!store.canAdd)
            }
            Section {
                Toggle("Message when a session ends", isOn: $settings.notify)
                Picker("Sound", selection: Binding(get: { settings.chime }, set: pick)) {
                    Text("None").tag("")
                    Divider()
                    ForEach(Chime.names, id: \.self) { Text($0).tag($0) }
                }
                Toggle("Start at login", isOn: Binding(get: { login.isOn }, set: login.set))
                if login.needsApproval {
                    Button("Allow Pomo in Login Items…") { SMAppService.openSystemSettingsLoginItems() }
                }
                if let problem = login.problem {
                    Text(problem).font(.callout).foregroundStyle(.red)
                }
            }
        }
        .formStyle(.grouped)
        .frame(width: 340)
        .fixedSize()
        .onReceive(NotificationCenter.default.publisher(for: NSWindow.didBecomeKeyNotification)) { _ in login.refresh() }
    }

    private func nameRow(_ name: SessionName) -> some View {
        HStack(spacing: 8) {
            Circle().fill(store.color(name.id)).frame(width: 9, height: 9)
            TextField("Name", text: Binding(get: { name.title }, set: { store.rename(name.id, to: $0) }))
                .labelsHidden()
                .textFieldStyle(.plain)
            Button { store.removeName(name.id) } label: { Image(systemName: "minus.circle") }
                .buttonStyle(.borderless)
                .disabled(store.active.count == 1)
                .help("Remove. Past sessions keep the name.")
                .accessibilityLabel("Remove \(store.title(name.id))")
        }
    }

    /// Plays the sound too, so you hear what you picked.
    private func pick(_ name: String) {
        settings.chime = name
        Chime.play(name)
    }

    private func minutes(_ name: String, _ value: Binding<Int>, _ range: ClosedRange<Int>) -> some View {
        Stepper(value: value, in: range) {
            LabeledContent(name, value: "\(value.wrappedValue) min")
        }
    }
}
