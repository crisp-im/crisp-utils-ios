import CrispDomain
import Testing

struct LocaleIdTests {
  @Test func parsesLanguageCode() {
    #expect(LocaleId(identifier: "en").languageCode == "en")
    #expect(LocaleId(identifier: "EN").languageCode == "en")
  }

  @Test func parsesLanguageAndCountryCode() {
    let id1 = LocaleId(identifier: "en-US")
    #expect(id1.languageCode == "en")
    #expect(id1.countryCode == "US")

    let id2 = LocaleId(identifier: "EN-us")
    #expect(id2.languageCode == "en")
    #expect(id2.countryCode == "US")

    let id3 = LocaleId(identifier: "en-us")
    #expect(id3.languageCode == "en")
    #expect(id3.countryCode == "US")
  }

  @Test func skipsAdditionalIdentifierParts() {
    let id1 = LocaleId(identifier: "de-CH-something-else")
    #expect(id1.languageCode == "de")
    #expect(id1.countryCode == "CH")
  }

  @Test func fallsBackToEnglish() {
    #expect(LocaleId(identifier: "").languageCode == "en")
    #expect(LocaleId(identifier: "a").languageCode == "en")
  }
}
