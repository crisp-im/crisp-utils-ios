import Foundation

public typealias JSONDictionary = [String: JSONValue]
public typealias JSONArray = [JSONValue]

/// A structural representation of a JSON value.
public enum JSONValue: Sendable, Equatable {
  case null
  case bool(Bool)
  case string(String)
  case int(Int)
  case double(Double)
  case dictionary(JSONDictionary)
  case array(JSONArray)
}

extension JSONValue: Decodable {
  public init(from decoder: any Decoder) throws {
    let container = try decoder.singleValueContainer()

    if container.decodeNil() {
      self = .null
    } else if let value = try? container.decode(Int.self) {
      self = .int(value)
    } else if let value = try? container.decode(Bool.self) {
      self = .bool(value)
    } else if let value = try? container.decode(String.self) {
      self = .string(value)
    } else if let value = try? container.decode(Double.self) {
      self = .double(value)
    } else if let value = try? container.decode(JSONDictionary.self) {
      self = .dictionary(value)
    } else if let value = try? container.decode(JSONArray.self) {
      self = .array(value)
    } else {
      throw DecodingError.dataCorruptedError(in: container, debugDescription: "Invalid JSON value.")
    }
  }
}

extension JSONValue: Encodable {
  public func encode(to encoder: any Encoder) throws {
    var container = encoder.singleValueContainer()

    switch self {
    case let .bool(value):
      try container.encode(value)
    case let .string(value):
      try container.encode(value)
    case let .int(value):
      try container.encode(value)
    case let .double(value):
      try container.encode(value)
    case let .dictionary(value):
      try container.encode(value)
    case let .array(value):
      try container.encode(value)
    case .null:
      try container.encodeNil()
    }
  }
}

public extension JSONValue {
  /// The wrapped value as a loosely-typed Foundation object.
  ///
  /// `null` maps to `NSNull`, matching `JSONSerialization` conventions.
  var value: Any {
    switch self {
    case .null:
      NSNull()
    case let .bool(value):
      value
    case let .string(value):
      value
    case let .int(value):
      value
    case let .double(value):
      value
    case let .dictionary(value):
      value.mapValues(\.value)
    case let .array(value):
      value.map(\.value)
    }
  }
}
