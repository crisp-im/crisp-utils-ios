import Foundation

public struct Origin:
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

public extension Origin {
  init?(segment: Segment) {
    guard let urn = origins.first(where: { $0.segment == segment })?.urn else {
      return nil
    }
    self = urn
  }

  func toSegment() -> Segment? {
    if self == .chat {
      return .chat
    }

    if self == .email {
      return .email
    }

    return origins.first(where: { $0.urn == self })?.segment
  }
}

public extension Origin {
  static let local: Self = "local"
  static let network: Self = "network"
  static let update: Self = "update"
  static let trigger: Self = "urn:crisp.im:triggers:0"

  static let chat: Self = "chat"
  static let email: Self = "email"
  static let aircall: Self = "urn:crisp.im:aircall:0"
  static let contact: Self = "urn:crisp.im:contact-form:0"
  static let discord: Self = "urn:crisp.im:discord:0"
  static let github: Self = "urn:crisp.im:github:0"
  static let instagram: Self = "urn:crisp.im:instagram:0"
  static let klaviyo: Self = "urn:crisp.im:klaviyo:0"
  static let line: Self = "urn:crisp.im:line:0"
  static let messenger: Self = "urn:crisp.im:messenger:0"
  static let ringover: Self = "urn:crisp.im:ringover:0"
  static let sms: Self = "urn:crisp.im:twilio:0"
  static let telegram: Self = "urn:crisp.im:telegram:0"
  static let ticket: Self = "urn:crisp.im:ticket-center:0"
  static let twitter: Self = "urn:crisp.im:twitter:0"
  static let viber: Self = "urn:crisp.im:viber:0"
  static let whatsapp: Self = "urn:crisp.im:whatsapp:0"
}

private struct OriginSegmentTuple {
  let urn: Origin
  let segment: Segment
  let displayName: String
}

private let origins: [OriginSegmentTuple] = [
  .init(urn: .aircall, segment: "aircall", displayName: "Aircall"),
  .init(urn: .contact, segment: "contact", displayName: "Contact"),
  .init(urn: .discord, segment: "discord", displayName: "Discord"),
  .init(urn: .github, segment: "github", displayName: "Github"),
  .init(urn: .instagram, segment: "instagram", displayName: "Instagram"),
  .init(urn: .klaviyo, segment: "klaviyo", displayName: "Klaviyo"),
  .init(urn: .line, segment: "line", displayName: "Line"),
  .init(urn: .messenger, segment: "messenger", displayName: "Messenger"),
  .init(urn: .ringover, segment: "ringover", displayName: "ringover"),
  .init(urn: .sms, segment: "sms", displayName: "SMS"),
  .init(urn: .telegram, segment: "telegram", displayName: "Telegram"),
  .init(urn: .ticket, segment: "ticket", displayName: "Ticket"),
  .init(urn: .twitter, segment: "twitter", displayName: "Twitter"),
  .init(urn: .viber, segment: "viber", displayName: "Viber"),
  .init(urn: .whatsapp, segment: "whatsapp", displayName: "WhatsApp"),
]

public extension Origin {
  var isChannel: Bool {
    switch self.rawValue {
    case "chat", "email":
      true
    case _ where origins.contains(where: { $0.urn == self }):
      true
    default:
      // Could be "network", "diff", "history", "local", "update", "urn:crisp.im:triggers:0"…
      false
    }
  }

  var isGenericChannel: Bool {
    self.rawValue.hasPrefix("urn:") && !self.rawValue.hasPrefix("urn:crisp.im:")
  }

  var formattedResourceName: String? {
    switch self {
    case .chat:
      return "chat"
    case .email:
      return "email"
    default:
      break
    }

    if let name = origins.first(where: { $0.urn == self })?.displayName {
      return name
    }

    guard self.rawValue.hasPrefix("urn:") else {
      return self.rawValue.uppercasingFirstLetter()
    }

    let components = self.rawValue.dropFirst(4).components(separatedBy: ":")

    guard components.count == 3 else {
      return self.rawValue.uppercasingFirstLetter()
    }

    return components[1].uppercasingFirstLetter()
  }
}

private extension String {
  func uppercasingFirstLetter() -> String {
    prefix(1).uppercased() + dropFirst()
  }
}
