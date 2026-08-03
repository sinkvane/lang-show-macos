import AppKit
import ServiceManagement

@MainActor
final class StatusBarController: NSObject, NSMenuDelegate {
    private let statusItem: NSStatusItem
    private let launchAtLoginItem: NSMenuItem

    override init() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        launchAtLoginItem = NSMenuItem(title: "Автозапуск", action: #selector(toggleLaunchAtLogin), keyEquivalent: "")
        super.init()

        let menu = NSMenu()
        menu.delegate = self
        let titleItem = NSMenuItem(title: "Language Indicator", action: nil, keyEquivalent: "")
        titleItem.isEnabled = false
        menu.addItem(titleItem)
        menu.addItem(NSMenuItem.separator())

        launchAtLoginItem.target = self
        menu.addItem(launchAtLoginItem)
        menu.addItem(NSMenuItem.separator())

        let quitItem = NSMenuItem(title: "Quit", action: #selector(quit), keyEquivalent: "q")
        quitItem.target = self
        menu.addItem(quitItem)
        statusItem.menu = menu

        updateLanguageCode(LanguageMapper.fallbackCode)
        updateLaunchAtLoginState()
    }

    func updateLanguageCode(_ code: String) {
        statusItem.button?.title = code
        statusItem.button?.toolTip = "Current keyboard layout: \(code)"
    }

    @objc private func quit() {
        NSApplication.shared.terminate(nil)
    }

    @objc private func toggleLaunchAtLogin() {
        do {
            if SMAppService.mainApp.status == .enabled {
                try SMAppService.mainApp.unregister()
            } else {
                try SMAppService.mainApp.register()
            }
        } catch {
            NSLog("Could not update launch-at-login setting: %@", error.localizedDescription)
        }

        updateLaunchAtLoginState()
    }

    func menuWillOpen(_ menu: NSMenu) {
        updateLaunchAtLoginState()
    }

    private func updateLaunchAtLoginState() {
        launchAtLoginItem.state = SMAppService.mainApp.status == .enabled ? .on : .off
    }
}
