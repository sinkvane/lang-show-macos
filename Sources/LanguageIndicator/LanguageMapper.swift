import Foundation

enum LanguageMapper {
    static let fallbackCode = "EN"

    // Add ISO language codes and their two-letter Latin menu-bar labels here.
    private static let codesByLanguageCode: [String: String] = [
        "en": "EN",
        "ru": "RU"
    ]

    static func code(forLanguageCodes languageCodes: [String]) -> String {
        for languageCode in languageCodes {
            let baseLanguageCode = languageCode
                .replacingOccurrences(of: "_", with: "-")
                .split(separator: "-", maxSplits: 1)
                .first
                .map(String.init)?
                .lowercased()

            if let baseLanguageCode, let indicatorCode = codesByLanguageCode[baseLanguageCode] {
                return indicatorCode
            }
        }

        return fallbackCode
    }
}
