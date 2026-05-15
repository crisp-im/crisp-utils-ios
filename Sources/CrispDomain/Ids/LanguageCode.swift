import Foundation

/// Represents a ISO 639-1 language code.
public struct LanguageCode:
  Codable,
  Hashable,
  CustomStringConvertible,
  ExpressibleByStringLiteral,
  CustomDebugStringConvertible,
  RawRepresentable,
  Sendable
{
  public var rawValue: String

  public init(rawValue: String) {
    self.rawValue = rawValue.lowercased()
  }

  public init(stringLiteral value: StringLiteralType) {
    self.init(rawValue: value)
  }

  public var description: String {
    self.rawValue
  }

  public var debugDescription: String {
    self.rawValue
  }
}
