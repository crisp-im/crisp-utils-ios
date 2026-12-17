import CrispDomain
import Foundation
import Testing

struct ConversationMessageContentDecodingTests {
  struct Fixture: CustomTestStringConvertible {
    var name: String
    var type: ConversationMessageType
    var content: String
    var preview: String?
    var expected: ConversationMessageContent

    var testDescription: String {
      self.name
    }

    var json: Data {
      var json = #"{ "type": "\#(self.type.rawValue)", "content": \#(self.content)"#
      if let preview {
        json += #", "preview": \#(preview)"#
      }
      return Data((json + " }").utf8)
    }
  }

  static let fixtures: [Fixture] = [
    Fixture(
      name: "text",
      type: .text,
      content: #""Hello""#,
      expected: .text("Hello"),
    ),
    Fixture(
      name: "text with link preview",
      type: .text,
      content: #""Look at this""#,
      preview: """
      [{
        "title": "Example",
        "website": "example.com",
        "url": "https://example.com/article",
        "preview": { "excerpt": "An article", "image": "https://example.com/image.png" }
      }]
      """,
      expected: .textWithAttachment(
        "Look at this",
        .init(
          title: "Example",
          website: "example.com",
          url: URL(string: "https://example.com/article")!,
        ),
        .init(excerpt: "An article", image: URL(string: "https://example.com/image.png")!),
      ),
    ),
    Fixture(
      name: "text with link preview without image",
      type: .text,
      content: #""Look at this""#,
      preview: """
      [{ "title": "Example", "website": "example.com", "url": "https://example.com/article" }]
      """,
      expected: .textWithAttachment(
        "Look at this",
        .init(
          title: "Example",
          website: "example.com",
          url: URL(string: "https://example.com/article")!,
        ),
        nil,
      ),
    ),
    Fixture(
      name: "text with video preview",
      type: .text,
      content: #""Watch this""#,
      preview: """
      [{
        "title": "Video",
        "website": "youtube.com",
        "url": "https://www.youtube.com/watch?v=1",
        "preview": {
          "image": "https://img.youtube.com/1.jpg",
          "embed": "https://www.youtube.com/embed/1"
        }
      }]
      """,
      expected: .textWithVideoAttachment(
        "Watch this",
        .init(
          title: "Video",
          website: "youtube.com",
          url: URL(string: "https://www.youtube.com/watch?v=1")!,
        ),
        .init(
          excerpt: nil,
          image: URL(string: "https://img.youtube.com/1.jpg")!,
          embed: URL(string: "https://www.youtube.com/embed/1")!,
        ),
      ),
    ),
    Fixture(
      name: "note",
      type: .note,
      content: #""A note""#,
      expected: .note("A note"),
    ),
    Fixture(
      name: "file",
      type: .file,
      content: #"{ "name": "a.pdf", "type": "application/pdf", "url": "https://example.com/a.pdf" }"#,
      expected: .file(
        .init(
          name: "a.pdf",
          mimeType: "application/pdf",
          url: URL(string: "https://example.com/a.pdf")!,
        ),
      ),
    ),
    Fixture(
      name: "animation",
      type: .animation,
      content: #"{ "type": "image/gif", "url": "https://example.com/a.gif" }"#,
      expected: .animation(
        .init(mimeType: "image/gif", url: URL(string: "https://example.com/a.gif")!),
      ),
    ),
    Fixture(
      name: "audio",
      type: .audio,
      content: #"{ "type": "audio/mpeg", "url": "https://example.com/a.mp3", "duration": 12 }"#,
      expected: .audio(
        .init(
          mimeType: "audio/mpeg",
          url: URL(string: "https://example.com/a.mp3")!,
          duration: 12,
        ),
      ),
    ),
    Fixture(
      name: "picker",
      type: .picker,
      content: """
      {
        "id": "p1",
        "text": "Pick one",
        "choices": [{ "label": "A", "selected": true, "value": "a" }],
        "required": true
      }
      """,
      expected: .picker(
        .init(
          id: "p1",
          text: "Pick one",
          choices: [.init(label: "A", selected: true, value: "a")],
          required: true,
        ),
      ),
    ),
    Fixture(
      name: "field",
      type: .field,
      content: #"{ "id": "f1", "text": "Email", "explain": "Your email", "value": "a@b.c" }"#,
      expected: .field(
        .init(id: "f1", text: "Email", explain: "Your email", required: nil, value: "a@b.c"),
      ),
    ),
    Fixture(
      name: "event",
      type: .event,
      content: #"{ "namespace": "state:resolved" }"#,
      expected: .event(.init(type: .stateResolved, text: nil)),
    ),
    Fixture(
      name: "carousel",
      type: .carousel,
      content: """
      {
        "text": "Products",
        "targets": [{
          "title": "Shoe",
          "description": "A shoe",
          "actions": [{ "label": "Buy", "url": "https://example.com/buy" }]
        }]
      }
      """,
      expected: .carousel(
        .init(
          text: "Products",
          targets: [
            .init(
              title: "Shoe",
              description: "A shoe",
              actions: [.init(label: "Buy", url: URL(string: "https://example.com/buy")!)],
            ),
          ],
        ),
      ),
    ),
  ]

  @available(iOS 15, macOS 12, macCatalyst 15, *)
  @Test(arguments: fixtures)
  func decodesWithConfiguration(fixture: Fixture) throws {
    let message = try JSONDecoder().decode(ConfiguredMessage.self, from: fixture.json)
    #expect(message.content == fixture.expected)
  }

  @Test(arguments: fixtures)
  func decodesWithContext(fixture: Fixture) throws {
    let decoder = JSONDecoder()
    decoder.userInfo[ConversationMessageDecodingContext.userInfoKey] =
      ConversationMessageDecodingContext()

    let message = try decoder.decode(ContextMessage.self, from: fixture.json)
    #expect(message.content == fixture.expected)
  }

  @available(iOS 15, macOS 12, macCatalyst 15, *)
  @Test func reportsTypeMismatchAtContentWithConfiguration() {
    let json = Data(#"{ "type": "file", "content": "Hello" }"#.utf8)

    #expect {
      try JSONDecoder().decode(ConfiguredMessage.self, from: json)
    } throws: { error in
      guard case let DecodingError.typeMismatch(_, context) = error else {
        return false
      }
      return context.codingPath.map(\.stringValue) == ["content"]
    }
  }

  @available(iOS 15, macOS 12, macCatalyst 15, *)
  @Test func decodesOnSeveralThreadsWithOneDecoder() async throws {
    let decoder = JSONDecoder()
    let text = try #require(Self.fixtures.first { $0.name == "text" })
    let file = try #require(Self.fixtures.first { $0.name == "file" })

    try await withThrowingTaskGroup(of: Void.self) { group in
      for index in 0 ..< 2000 {
        let fixture = index.isMultiple(of: 2) ? text : file
        group.addTask {
          let message = try decoder.decode(ConfiguredMessage.self, from: fixture.json)
          #expect(message.content == fixture.expected)
        }
      }
      try await group.waitForAll()
    }
  }
}

@available(iOS 15, macOS 12, macCatalyst 15, *)
private struct ConfiguredMessage: Decodable {
  private enum CodingKeys: String, CodingKey {
    case type
    case content
    case preview
  }

  var content: ConversationMessageContent

  init(from decoder: any Decoder) throws {
    let container = try decoder.container(keyedBy: CodingKeys.self)
    let type = try container.decode(ConversationMessageType.self, forKey: .type)
    let previews = try container.decodeIfPresent([TextMessagePreview].self, forKey: .preview)
    self.content = try container.decode(
      ConversationMessageContent.self,
      forKey: .content,
      configuration: .init(messageType: type, textMessagePreviews: previews),
    )
  }
}

private struct ContextMessage: Decodable {
  private enum CodingKeys: String, CodingKey {
    case type
    case content
    case preview
  }

  var content: ConversationMessageContent

  init(from decoder: any Decoder) throws {
    let context = try #require(
      decoder.userInfo[ConversationMessageDecodingContext.userInfoKey]
        as? ConversationMessageDecodingContext,
    )
    let container = try decoder.container(keyedBy: CodingKeys.self)
    context.messageType = try container.decode(ConversationMessageType.self, forKey: .type)
    context.textMessagePreviews = try container.decodeIfPresent(
      [TextMessagePreview].self,
      forKey: .preview,
    )
    self.content = try container.decode(ConversationMessageContent.self, forKey: .content)
  }
}
