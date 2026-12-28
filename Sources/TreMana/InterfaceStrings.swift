import Foundation
import TreManaCore

enum InterfaceStrings {
    static func lookup(_ key: String, locale: Locale) -> String {
        let code = LanguagePreference.resolve(locale.identifier, preferredLanguages: [])
        guard let path = Bundle.main.path(forResource: code, ofType: "lproj"),
              let bundle = Bundle(path: path) else { return key }
        return bundle.localizedString(forKey: key, value: key, table: nil)
    }

    static func integers(_ key: String, _ values: Int..., locale: Locale) -> String {
        String(format: lookup(key, locale: locale), locale: locale, arguments: values.map { Int64($0) })
    }

    // Only the app-owned prefix is translated. Names and server responses are data.
    static func message(_ text: String, locale: Locale) -> String {
        let versionKey = "RPC version %lld is not yet supported. TreMana currently supports RPC 16 and 17."
        if text.hasPrefix("RPC version "), let version = Int(text.split(separator: " ").dropFirst(2).first ?? ""),
           text == versionKey.replacingOccurrences(of: "%lld", with: String(version)) {
            return integers(versionKey, version, locale: locale)
        }
        for prefix in ["Added: ", "Already exists: ", "Transmission RPC error: ", "Transmission returned HTTP "] {
            if text.hasPrefix(prefix) {
                return lookup(prefix, locale: locale) + String(text.dropFirst(prefix.count))
            }
        }
        for prefix in ["Strict file queue paused: ", "Connected, but saving failed: "] {
            if text.hasPrefix(prefix) {
                let detail = String(text.dropFirst(prefix.count))
                return lookup(prefix, locale: locale) + lookup(detail, locale: locale)
            }
        }
        return lookup(text, locale: locale)
    }
}
