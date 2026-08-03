import AppKit

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private var statusBarController: StatusBarController?
    private var keyboardLayoutMonitor: KeyboardLayoutMonitor?

    func applicationDidFinishLaunching(_ notification: Notification) {
        let controller = StatusBarController()
        let monitor = KeyboardLayoutMonitor { [weak controller] languageCode in
            controller?.updateLanguageCode(languageCode)
        }

        statusBarController = controller
        keyboardLayoutMonitor = monitor
        monitor.start()
    }
}
