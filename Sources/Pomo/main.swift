import AppKit

// "make uninstall" runs this, so that no login item is left behind.
if CommandLine.arguments.contains("--remove-login-item") {
    let login = LoginItem()
    if login.isOn { login.set(false) }
    exit(login.problem == nil ? 0 : 1)
}

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.setActivationPolicy(.accessory)
app.run()
