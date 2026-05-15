import Foundation

/// Identifies a language and country code in the Crisp API.
public struct LocaleId:
  Hashable,
  CustomStringConvertible,
  ExpressibleByStringLiteral,
  Sendable
{
  /// The language code of the locale (ISO 639-1).
  ///
  /// https://en.wikipedia.org/wiki/List_of_ISO_639-1_codes
  public let languageCode: LanguageCode

  /// The country code of the locale (ISO 3166-1 alpha-2), or nil if it has none.
  ///
  /// https://en.wikipedia.org/wiki/List_of_ISO_3166_country_codes
  public let countryCode: CountryCode?

  public var identifier: String {
    if let countryCode {
      return "\(self.languageCode.rawValue)-\(countryCode.rawValue)"
    }
    return self.languageCode.rawValue
  }

  public init(stringLiteral value: String) {
    self.init(identifier: value)
  }

  public init(identifier: String) {
    guard identifier.count >= 2 else {
      self.languageCode = "en"
      self.countryCode = nil
      return
    }
    let parts = identifier.split(separator: "-")
    self.languageCode = parts.first
      .map { LanguageCode(rawValue: String($0)) } ?? LanguageCode(rawValue: identifier)
    self.countryCode = parts.count > 1 ? CountryCode(rawValue: String(parts[1])) : nil
  }

  public init(languageCode: LanguageCode, countryCode: CountryCode?) {
    self.languageCode = languageCode
    self.countryCode = countryCode
  }

  public var description: String {
    self.identifier
  }
}

extension LocaleId: Codable {
  public init(from decoder: any Decoder) throws {
    let container = try decoder.singleValueContainer()
    try self.init(identifier: container.decode(String.self))
  }

  public func encode(to encoder: any Encoder) throws {
    var container = encoder.singleValueContainer()
    try container.encode(self.identifier)
  }
}
