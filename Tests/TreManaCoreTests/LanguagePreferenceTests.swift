import Testing
@testable import TreManaCore

@Suite("Interface language selection")
struct LanguagePreferenceTests {
    @Test func systemRussianMatchesRegionalTag() {
        #expect(LanguagePreference.resolve("system", preferredLanguages: ["ru-RU", "en-US"]) == "ru")
        #expect(LanguagePreference.resolve("system", preferredLanguages: ["ru_RU", "en-US"]) == "ru")
    }

    @Test func explicitChoiceOverridesSystemOrder() {
        #expect(LanguagePreference.resolve("en", preferredLanguages: ["ru-RU"]) == "en")
        #expect(LanguagePreference.resolve("ru", preferredLanguages: ["en-US"]) == "ru")
    }

    @Test func unsupportedPreferredLanguagesUseFirstSupportedOrEnglish() {
        #expect(LanguagePreference.resolve("system", preferredLanguages: ["de-DE", "ru-RU"]) == "ru")
        #expect(LanguagePreference.resolve("system", preferredLanguages: ["fr-FR"]) == "en")
        #expect(LanguagePreference.resolve("unexpected", preferredLanguages: ["ru-RU"]) == "ru")
    }

    @Test func emptyPreferencesFallbackToEnglish() {
        #expect(LanguagePreference.resolve("system", preferredLanguages: []) == "en")
    }

    @Test func japaneseAndFallbacks() {
        #expect(LanguagePreference.resolve("system", preferredLanguages: ["fr", "ja-JP", "ru"]) == "ja")
        #expect(LanguagePreference.resolve("ja", preferredLanguages: ["ru"]) == "ja")
        #expect(LanguagePreference.resolve("system", preferredLanguages: ["JA_JP"]) == "ja")
        #expect(LanguagePreference.resolve("ru", preferredLanguages: ["ja"]) == "ru")
        #expect(LanguagePreference.resolve("system", preferredLanguages: ["jafoo", "ja-", "ru"]) == "ru")
        #expect(LanguagePreference.resolve("zh-Hans", preferredLanguages: ["ja"]) == "ja")
        #expect(LanguagePreference.supportedCodes == ["en", "ru", "ja"])
    }

    @Test func scriptMatchingUsesOnlyInstalledVariants() {
        let variants = ["zh-Hans", "zh-Hant"]
        #expect(LanguagePreference.match("zh-Hant-CN", available: variants) == "zh-Hant")
        #expect(LanguagePreference.match("zh_TW", available: variants) == "zh-Hant")
        #expect(LanguagePreference.match("zh-CN", available: variants) == "zh-Hans")
        #expect(LanguagePreference.match("zh-Hant", available: ["zh-Hans"]) == nil)
    }
}
