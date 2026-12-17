import CrispUtils
import Foundation

/// The message type and text message previews that `ConversationMessageContent.init(from:)`
/// reads. The context is stored in the decoder's `userInfo` for `userInfoKey`.
///
/// Set `messageType` before you decode a `content`, and `textMessagePreviews` too for a text
/// message. Both stay set until they are overwritten, so reset the previews for a text message
/// that has none. It would get the previews of an earlier message otherwise.
///
/// We lock each property access, but not the time between setting `messageType` and the end of
/// the content decode. A second thread can therefore overwrite `messageType` before the first
/// one's content decode reads it, so a decoder with a context in its `userInfo` must not decode
/// on two threads at the same time. To share one decoder between threads, decode with
/// `ConversationMessageContent.DecodingConfiguration` instead.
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
