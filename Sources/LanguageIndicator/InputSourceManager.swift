import AppKit
import Carbon.HIToolbox

/// Keeps the app's view of macOS keyboard input sources up to date.
///
/// The manager is the only place that knows about Text Input Services. Clients
/// receive an already resolved, two-letter label and never need to maintain a
/// list of keyboard layouts themselves.
@MainActor
final class InputSourceManager {
    struct InputSource: Equatable, Identifiable {
        let id: String
        let name: String
        let languageCodes: [String]
        let abbreviation: String
    }

    // These are deliberately only fallbacks for sources that do not provide a
    // usable locale language code. User-configurable aliases can be added here
    // later without changing the rest of the application.
    private static let fallbackAbbreviationsByName = [
        "u.s.": "EN",
        "abc": "EN",
        "russian": "RU"
    ]

    private let onCurrentInputSourceChange: (String) -> Void
    private var selectedSourceObserver: NSObjectProtocol?
    private var enabledSourcesObserver: NSObjectProtocol?
    private(set) var inputSources: [InputSource] = []

    init(onCurrentInputSourceChange: @escaping (String) -> Void) {
        self.onCurrentInputSourceChange = onCurrentInputSourceChange
    }

    func start() {
        refreshInputSources()
        publishCurrentInputSource()

        selectedSourceObserver = DistributedNotificationCenter.default().addObserver(
            forName: Notification.Name(kTISNotifySelectedKeyboardInputSourceChanged as String),
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.refreshInputSources()
                self?.publishCurrentInputSource()
            }
        }
        enabledSourcesObserver = DistributedNotificationCenter.default().addObserver(
            forName: Notification.Name(kTISNotifyEnabledKeyboardInputSourcesChanged as String),
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.refreshInputSources()
                self?.publishCurrentInputSource()
            }
        }

    }

    private func refreshInputSources() {
        let properties = [
            kTISPropertyInputSourceCategory!: kTISCategoryKeyboardInputSource!
        ] as NSDictionary
        let sources = TISCreateInputSourceList(properties, true).takeRetainedValue() as NSArray
        inputSources = sources.map { $0 as! TISInputSource }.compactMap(makeInputSource)
    }

    private func publishCurrentInputSource() {
        let source = TISCopyCurrentKeyboardInputSource().takeRetainedValue()
        let id = stringProperty(kTISPropertyInputSourceID, from: source)
        let currentSource = id.flatMap { id in inputSources.first { $0.id == id } } ?? makeInputSource(source)
        onCurrentInputSourceChange(currentSource?.abbreviation ?? "??")
    }

    private func makeInputSource(_ source: TISInputSource) -> InputSource? {
        guard let id = stringProperty(kTISPropertyInputSourceID, from: source) else {
            return nil
        }

        let name = stringProperty(kTISPropertyLocalizedName, from: source) ?? id
        let languageCodes = languageCodes(from: source)
        return InputSource(
            id: id,
            name: name,
            languageCodes: languageCodes,
            abbreviation: abbreviation(languageCodes: languageCodes, sourceName: name)
        )
    }

    private func abbreviation(languageCodes: [String], sourceName: String) -> String {
        for languageCode in languageCodes {
            let locale = Locale(identifier: languageCode.replacingOccurrences(of: "_", with: "-"))
            if let code = locale.language.languageCode?.identifier.uppercased(), code.count == 2 {
                return code
            }
        }

        if let fallback = Self.fallbackAbbreviationsByName[sourceName.lowercased()] {
            return fallback
        }

        let letters = sourceName.uppercased().unicodeScalars.filter { CharacterSet.letters.contains($0) }
        let abbreviation = String(String.UnicodeScalarView(letters).prefix(2))
        return abbreviation.count == 2 ? abbreviation : "??"
    }

    private func languageCodes(from source: TISInputSource) -> [String] {
        guard let property = TISGetInputSourceProperty(source, kTISPropertyInputSourceLanguages) else {
            return []
        }

        let languages = Unmanaged<CFArray>.fromOpaque(property).takeUnretainedValue() as NSArray
        return languages.compactMap { $0 as? String }
    }

    private func stringProperty(_ property: CFString, from source: TISInputSource) -> String? {
        guard let value = TISGetInputSourceProperty(source, property) else {
            return nil
        }
        return Unmanaged<CFString>.fromOpaque(value).takeUnretainedValue() as String
    }
}
