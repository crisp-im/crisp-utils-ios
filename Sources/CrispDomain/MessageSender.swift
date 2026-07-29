import Foundation

@frozen public enum MessageSender: String, Codable, Sendable {
  case user
  case `operator`
}
