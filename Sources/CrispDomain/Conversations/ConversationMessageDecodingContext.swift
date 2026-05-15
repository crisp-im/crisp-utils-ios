import CrispUtils
import Foundation

// @unchecked since we're using an UnfairLock to synchronize access
// swiftlint:disable:next no_unchecked_sendable
public final class ConversationMessageDecodingContext: @unchecked Sendable {
  // swiftlint:disable:next force_unwrapping
  public static let userInfoKey = CodingUserInfoKey(rawValue: "context")!

  private let lock = UnfairLock()
  private var _messageType: ConversationMessageType?
  private var _textMessagePreviews: [TextMessagePreview]?

  public var messageType: ConversationMessageType? {
    get { self.lock.synchronized { self._messageType } }
    set { self.lock.synchronized { self._messageType = newValue }}
  }

  public var textMessagePreviews: [TextMessagePreview]? {
    get { self.lock.synchronized { self._textMessagePreviews } }
    set { self.lock.synchronized { self._textMessagePreviews = newValue }}
  }

  public init() {}
}
