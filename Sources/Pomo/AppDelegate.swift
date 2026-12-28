import AppKit

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private var controller: StatusController?

    func applicationDidFinishLaunching(_ notification: Notification) {
        let login = LoginItem()
        login.enableOnFirstLaunch()
        let settings = Settings()
        let store = HistoryStore(file: HistoryStore.standardFile)
        let session = Session(settings: settings, store: store)
        controller = StatusController(
            session: session, settings: settings, store: store, login: login)
    }
}
