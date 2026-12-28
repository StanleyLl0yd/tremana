import Foundation

public enum LanguagePreference {
    public static let storageKey = "com.sl.tremana.interface-language"
    public static let automatic = "system"
    public static let languages: [(code: String, name: String)] = [
        (code: "en", name: "English"),
        (code: "ru", name: "Русский"),
        (code: "ja", name: "日本語")
    ]
    public static let supportedCodes = languages.map { $0.code }

    public static func resolve(_ stored: String, preferredLanguages: [String]) -> String {
        if let choice = match(stored, available: supportedCodes) { return choice }
        for tag in preferredLanguages {
            if let choice = match(tag, available: supportedCodes) { return choice }
        }
        return "en"
    }

    static func match(_ tag: String, available: [String]) -> String? {
        let normalized = tag.replacingOccurrences(of: "_", with: "-").lowercased()
        let parts = normalized.split(separator: "-", omittingEmptySubsequences: false)
        guard let base = parts.first, !parts.contains("") else { return nil }
        if let exact = available.first(where: { $0.lowercased() == normalized }) { return exact }
        // Keep script variants separate, even when the preferred tag only supplies a region.
        if available.contains(where: { $0.lowercased().hasPrefix(String(base) + "-") }),
           let script = Locale.Language(identifier: normalized).script?.identifier {
            let code = "\(base)-\(script)"
            if available.contains(code) { return code }
        }
        return available.first { $0 == String(base) }
    }
}
