import Foundation

public struct Segment:
  Codable,
  Hashable,
  RawRepresentable,
  CustomStringConvertible,
  ExpressibleByStringLiteral,
  CustomDebugStringConvertible,
  Sendable
{
  public let rawValue: String

  public init(stringLiteral value: String) {
    self.init(rawValue: value)
  }

  public init(rawValue value: String) {
    self.rawValue = value.lowercased()
  }

  public var debugDescription: String {
    self.rawValue
  }

  public var description: String {
    self.rawValue
  }
}

public extension Segment {
  static let chat: Self = "chat"
  static let email: Self = "email"
}
