import Foundation

@frozen public enum ConversationMessageContent: Equatable, Sendable {
  public struct WebsiteAttachment: Codable, Equatable, Sendable {
    public var title: String
    public var website: String
    public var url: URL

    public init(title: String, website: String, url: URL) {
      self.title = title
      self.website = website
      self.url = url
    }
  }

  public struct AttachmentPreview: Codable, Equatable, Sendable {
    public var excerpt: String?
    public var image: URL

    public init(excerpt: String?, image: URL) {
      self.excerpt = excerpt
      self.image = image
    }
  }

  public struct EmbeddedPreview: Codable, Equatable, Sendable {
    public var excerpt: String?
    public var image: URL
    public var embed: URL

    public init(excerpt: String?, image: URL, embed: URL) {
      self.excerpt = excerpt
      self.image = image
      self.embed = embed
    }
  }

  public struct FieldValue: Codable, Equatable, Sendable {
    public var id: FieldId
    public var text: String
    public var explain: String
    public var required: Bool?
    public var value: String?

    public init(id: FieldId, text: String, explain: String, required: Bool?, value: String?) {
      self.id = id
      self.text = text
      self.explain = explain
      self.required = required
      self.value = value
    }
  }

  public struct File: Codable, Equatable, Sendable {
    private enum CodingKeys: String, CodingKey {
      case name
      case mimeType = "type"
      case url
    }

    public var name: String
    public var mimeType: String
    public var url: URL

    public init(name: String, mimeType: String, url: URL) {
      self.name = name
      self.mimeType = mimeType
      self.url = url
    }
  }

  public struct AudioFile: Codable, Equatable, Sendable {
    private enum CodingKeys: String, CodingKey {
      case mimeType = "type"
      case url
      case duration
    }

    public var mimeType: String
    public var url: URL
    public var duration: Int

    public init(mimeType: String, url: URL, duration: Int) {
      self.mimeType = mimeType
      self.url = url
      self.duration = duration
    }
  }

  public struct ImageFile: Codable, Equatable, Sendable {
    private enum CodingKeys: String, CodingKey {
      case mimeType = "type"
      case url
    }

    public var mimeType: String
    public var url: URL

    public init(mimeType: String, url: URL) {
      self.mimeType = mimeType
      self.url = url
    }
  }

  public struct PickerValue: Codable, Equatable, Sendable {
    public struct Choice: Codable, Equatable, Sendable {
      public struct Action: Codable, Equatable, Sendable {
        @frozen public enum Kind: String, Codable, Equatable, Sendable {
          case link
          case frame
        }

        public var type: Kind
        public var target: URL

        public init(type: Kind, target: URL) {
          self.type = type
          self.target = target
        }
      }

      public var label: String
      public var icon: String?
      public var selected: Bool
      public var value: String
      public var action: Action?

      public init(
        label: String,
        icon: String? = nil,
        selected: Bool,
        value: String,
        action: Action? = nil,
      ) {
        self.label = label
        self.icon = icon
        self.selected = selected
        self.value = value
        self.action = action
      }
    }

    public var id: PickerId
    public var text: String
    public var choices: [Choice]
    public var required: Bool?

    public init(
      id: PickerId,
      text: String,
      choices: [ConversationMessageContent.PickerValue.Choice],
      required: Bool?,
    ) {
      self.id = id
      self.text = text
      self.choices = choices
      self.required = required
    }
  }

  public struct CarouselValue: Codable, Equatable, Sendable {
    public struct Target: Codable, Equatable, Sendable {
      public struct Action: Codable, Equatable, Sendable {
        public var label: String
        public var url: URL

        public init(label: String, url: URL) {
          self.label = label
          self.url = url
        }
      }

      public var title: String
      public var description: String
      public var image: URL?
      public var actions: [Action]

      public init(title: String, description: String, image: URL? = nil, actions: [Action]) {
        self.title = title
        self.description = description
        self.image = image
        self.actions = actions
      }
    }

    public var text: String
    public var targets: [Target]

    public init(text: String, targets: [Target]) {
      self.text = text
      self.targets = targets
    }
  }

  public struct Event: Codable, Equatable, Sendable {
    public enum EventType: Codable, Equatable, Sendable {
      case stateResolved
      case userBlocked
      case reminderScheduled
      case threadStarted
      case threadEnded
      case participantAdded
      case participantRemoved
      case callStarted
      case callEnded
      case unknown(namespace: String)
    }

    public var type: EventType
    public var text: String?

    public init(type: ConversationMessageContent.Event.EventType, text: String?) {
      self.type = type
      self.text = text
    }
  }

  case animation(ImageFile)
  case audio(AudioFile)
  case carousel(CarouselValue)
  case event(Event)
  case field(FieldValue)
  case file(File)
  case note(String)
  case picker(PickerValue)
  case text(String)
  case textWithAttachment(String, WebsiteAttachment, AttachmentPreview?)
  case textWithVideoAttachment(String, WebsiteAttachment, EmbeddedPreview)
}

public extension ConversationMessageContent {
  var type: ConversationMessageType {
    switch self {
    case .text, .textWithAttachment, .textWithVideoAttachment:
      .text
    case .file:
      .file
    case .animation:
      .animation
    case .audio:
      .audio
    case .picker:
      .picker
    case .field:
      .field
    case .event:
      .event
    case .note:
      .note
    case .carousel:
      .carousel
    }
  }
}

public extension ConversationMessageContent {
  /// The message type and previews, which are sibling keys of `content` in a message's JSON. We
  /// need the type to know what to decode the content as.
  struct DecodingConfiguration: Sendable {
    public var messageType: ConversationMessageType
    /// The link previews of the message. For a text message we turn the first one into the
    /// attachment of a `.textWithAttachment` or `.textWithVideoAttachment`. For any other message
    /// type we ignore them.
    public var textMessagePreviews: [TextMessagePreview]?

    public init(
      messageType: ConversationMessageType,
      textMessagePreviews: [TextMessagePreview]? = nil,
    ) {
      self.messageType = messageType
      self.textMessagePreviews = textMessagePreviews
    }
  }
}

@available(iOS 15, macOS 12, macCatalyst 15, *)
extension ConversationMessageContent: DecodableWithConfiguration {
  /// Decodes the content as `configuration.messageType`. Every decode gets its own configuration,
  /// so one decoder can decode on several threads at the same time.
  public init(from decoder: any Decoder, configuration: DecodingConfiguration) throws {
    try self.init(decoding: decoder, configuration: configuration)
  }
}

extension ConversationMessageContent: Codable {
  /// Decodes the content as the `messageType` of the `ConversationMessageDecodingContext` that is
  /// stored in the decoder's `userInfo` for `ConversationMessageDecodingContext.userInfoKey`. We
  /// call `fatalError` when the context or its `messageType` is missing.
  public init(from decoder: any Decoder) throws {
    guard
      let context = decoder.userInfo[ConversationMessageDecodingContext.userInfoKey]
      as? ConversationMessageDecodingContext,
      let messageType = context.messageType
    else {
      fatalError("""
        Expected `messageType` to be set when decoding `ConversationMessageContent`. \
        Did you forget to set it?
      """)
    }

    try self.init(
      decoding: decoder,
      configuration: .init(
        messageType: messageType,
        textMessagePreviews: context.textMessagePreviews,
      ),
    )
  }

  private init(decoding decoder: any Decoder, configuration: DecodingConfiguration) throws {
    let container = try decoder.singleValueContainer()

    switch configuration.messageType {
    case .text:
      if let preview = configuration.textMessagePreviews?.first {
        let attachment = ConversationMessageContent.WebsiteAttachment(
          title: preview.title,
          website: preview.website,
          url: preview.url,
        )

        if let videoPreview = preview.preview?.videoPreview {
          self = try .textWithVideoAttachment(
            container.decode(String.self),
            attachment,
            videoPreview,
          )
        } else {
          self = try .textWithAttachment(
            container.decode(String.self),
            attachment,
            preview.preview?.attachmentPreview,
          )
        }
      } else {
        self = try .text(container.decode(String.self))
      }

    case .file:
      self = try .file(container.decode(File.self))

    case .animation:
      self = try .animation(container.decode(ImageFile.self))

    case .audio:
      self = try .audio(container.decode(AudioFile.self))

    case .picker:
      self = try .picker(container.decode(PickerValue.self))

    case .field:
      self = try .field(container.decode(FieldValue.self))

    case .event:
      self = try .event(container.decode(Event.self))

    case .note:
      self = try .note(container.decode(String.self))

    case .carousel:
      self = try .carousel(container.decode(CarouselValue.self))
    }
  }

  public func encode(to encoder: any Encoder) throws {
    var container = encoder.singleValueContainer()

    switch self {
    case let .text(text):
      try container.encode(text)
    case let .textWithAttachment(text, _, _):
      try container.encode(text)
    case let .textWithVideoAttachment(text, _, _):
      try container.encode(text)
    case let .file(file):
      try container.encode(file)
    case let .animation(animation):
      try container.encode(animation)
    case let .audio(audio):
      try container.encode(audio)
    case let .picker(picker):
      try container.encode(picker)
    case let .field(field):
      try container.encode(field)
    case let .event(event):
      try container.encode(event)
    case let .note(note):
      try container.encode(note)
    case let .carousel(carousel):
      try container.encode(carousel)
    }
  }
}

public extension ConversationMessageContent {
  /// Can be used for encoding contained previews
  var textMessagePreviews: [TextMessagePreview]? {
    switch self {
    case let .textWithAttachment(_, attachment, .some(preview)):
      [
        .init(
          title: attachment.title,
          website: attachment.website,
          url: attachment.url,
          preview: .init(excerpt: preview.excerpt, image: preview.image, embed: nil),
          stamped: nil,
        ),
      ]

    case let .textWithAttachment(_, attachment, .none):
      [
        .init(
          title: attachment.title,
          website: attachment.website,
          url: attachment.url,
          preview: nil,
          stamped: nil,
        ),
      ]

    case let .textWithVideoAttachment(_, attachment, preview):
      [
        .init(
          title: attachment.title,
          website: attachment.website,
          url: attachment.url,
          preview: .init(
            excerpt: preview.excerpt,
            image: preview.image,
            embed: preview.embed,
          ),
          stamped: nil,
        ),
      ]

    case .animation, .audio, .carousel, .event, .field, .file, .note, .picker, .text,
         .textWithAttachment:
      nil
    }
  }
}

extension ConversationMessageContent: CustomStringConvertible {
  public var description: String {
    switch self {
    case let .text(text):
      text

    case let .textWithVideoAttachment(text, _, _):
      text

    case let .textWithAttachment(text, _, _):
      text

    case .animation:
      "🎉"

    case .audio:
      "🎧"

    case let .field(value):
      value.text

    case let .file(value):
      "📦 \(value.name)"

    case let .picker(value):
      value.text

    case let .event(event):
      event.type.rawValue

    case let .note(note):
      note

    case let .carousel(value):
      value.text
    }
  }
}

public extension ConversationMessageContent.Event {
  private enum CodingKeys: String, CodingKey {
    case namespace
    case text
  }

  init(from decoder: any Decoder) throws {
    let container = try decoder.container(keyedBy: CodingKeys.self)
    self.type = try container.decode(EventType.self, forKey: .namespace)
    text = try container.decodeIfPresent(String.self, forKey: .text)
  }

  func encode(to encoder: any Encoder) throws {
    var container = encoder.container(keyedBy: CodingKeys.self)
    try container.encode(self.type.rawValue, forKey: .namespace)
    try container.encodeIfPresent(text, forKey: .text)
  }
}

extension ConversationMessageContent.Event.EventType: RawRepresentable {
  public init(rawValue: String) {
    switch rawValue {
    case Self.stateResolved.rawValue:
      self = .stateResolved
    case Self.userBlocked.rawValue:
      self = .userBlocked
    case Self.reminderScheduled.rawValue:
      self = .reminderScheduled
    case Self.threadStarted.rawValue:
      self = .threadStarted
    case Self.threadEnded.rawValue:
      self = .threadEnded
    case Self.participantAdded.rawValue:
      self = .participantAdded
    case Self.participantRemoved.rawValue:
      self = .participantRemoved
    case Self.callStarted.rawValue:
      self = .callStarted
    case Self.callEnded.rawValue:
      self = .callEnded
    default:
      self = .unknown(namespace: rawValue)
    }
  }

  public var rawValue: String {
    switch self {
    case .stateResolved:
      "state:resolved"
    case .userBlocked:
      "user:blocked"
    case .reminderScheduled:
      "reminder:scheduled"
    case .threadStarted:
      "thread:started"
    case .threadEnded:
      "thread:ended"
    case .participantAdded:
      "participant:added"
    case .participantRemoved:
      "participant:removed"
    case .callStarted:
      "call:started"
    case .callEnded:
      "call:ended"
    case let .unknown(namespace: namespace):
      namespace
    }
  }
}
