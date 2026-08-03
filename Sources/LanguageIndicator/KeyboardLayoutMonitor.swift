import AppKit
import Carbon.HIToolbox

@MainActor
final class KeyboardLayoutMonitor {
    private let onLanguageChange: (String) -> Void
    private var notificationObserver: NSObjectProtocol?

    init(onLanguageChange: @escaping (String) -> Void) {
        self.onLanguageChange = onLanguageChange
    }

    func start() {
        updateLanguageCode()

        let notificationName = Notification.Name(kTISNotifySelectedKeyboardInputSourceChanged as String)
        notificationObserver = DistributedNotificationCenter.default().addObserver(
            forName: notificationName,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.updateLanguageCode()
            }
        }
    }

    private func updateLanguageCode() {
        let inputSource = TISCopyCurrentKeyboardInputSource().takeRetainedValue()
        let languageCodes: [String] = TISGetInputSourceProperty(inputSource, kTISPropertyInputSourceLanguages)
            .map { property in
                let languages = Unmanaged<CFArray>.fromOpaque(property).takeUnretainedValue() as NSArray
                return languages.compactMap { $0 as? String }
            } ?? []

        onLanguageChange(LanguageMapper.code(forLanguageCodes: languageCodes))
    }
}
