import AppKit

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private var statusBarController: StatusBarController?
    private var inputSourceManager: InputSourceManager?

    func applicationDidFinishLaunching(_ notification: Notification) {
        let controller = StatusBarController()
        let manager = InputSourceManager { [weak controller] languageCode in
            controller?.updateLanguageCode(languageCode)
        }

        statusBarController = controller
        inputSourceManager = manager
        manager.start()
    }
}
