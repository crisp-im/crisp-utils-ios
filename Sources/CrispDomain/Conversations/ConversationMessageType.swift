import Foundation

@frozen public enum ConversationMessageType: String, Codable, Equatable, Sendable {
  case animation
  case audio
  case carousel
  case event
  case field
  case file
  case note
  case picker
  case text
}
