import Foundation

public struct AnyEncodable: Encodable {
  let value: any Encodable

  public init(_ value: any Encodable) {
    self.value = value
  }

  public func encode(to encoder: any Encoder) throws {
    try self.value.encode(to: encoder)
  }
}
