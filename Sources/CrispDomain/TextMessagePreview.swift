import Foundation

public struct TextMessagePreview: Codable, Sendable {
  public struct Preview: Codable, Sendable {
    public var excerpt: String?
    public var image: URL?
    public var embed: URL?
  }

  public var title: String
  public var website: String
  public var url: URL
  public var preview: Preview?
  public var stamped: Bool?
}

extension TextMessagePreview.Preview {
  private static let knownVideoHosts = Set<String>(
    [
      "youtube.com",
      "www.youtube.com",
      "vimeo.com",
      "www.vimeo.com",
    ],
  )

  var videoPreview: ConversationMessageContent.EmbeddedPreview? {
    guard
      let image,
      let videoURL = embed,
      let videoHost = videoURL.host?.lowercased(),
      Self.knownVideoHosts.contains(videoHost)
    else {
      return nil
    }
    return .init(excerpt: excerpt, image: image, embed: videoURL)
  }

  var attachmentPreview: ConversationMessageContent.AttachmentPreview? {
    guard let image else {
      return nil
    }
    return .init(excerpt: excerpt, image: image)
  }
}
