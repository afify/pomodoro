import Foundation
import ServiceManagement

/// "Start at login". macOS owns the setting, and it can change in System Settings.
@MainActor
final class LoginItem: ObservableObject {
    @Published private(set) var isOn = false
    @Published private(set) var needsApproval = false
    @Published private(set) var problem: String?

    init() { refresh() }

    func refresh() {
        let status = SMAppService.mainApp.status
        isOn = status == .enabled
        needsApproval = status == .requiresApproval
    }

    func set(_ on: Bool) {
        do {
            if on {
                try SMAppService.mainApp.register()
            } else {
                try SMAppService.mainApp.unregister()
            }
            problem = nil
        } catch {
            log.error("Could not change start at login: \(error)")
            problem = error.localizedDescription
        }
        refresh()
    }

    /// On by default, set once so that turning it off sticks. Only an installed
    /// copy registers: a build folder must never become the login item.
    func enableOnFirstLaunch() {
        let key = "loginItemSet"
        guard Bundle.main.bundlePath.contains("/Applications/"),
              !UserDefaults.standard.bool(forKey: key) else { return }
        set(true)
        if problem == nil { UserDefaults.standard.set(true, forKey: key) }
    }
}
