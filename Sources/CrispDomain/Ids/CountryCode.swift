import Foundation

/// Represents a ISO 3166-1 alpha-2 country code.
public struct CountryCode:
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
    self.rawValue = rawValue.uppercased()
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
