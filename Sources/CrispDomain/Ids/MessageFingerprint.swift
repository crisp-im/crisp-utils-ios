import CrispUtils
import Foundation

public struct MessageFingerprint:
  RawRepresentable,
  ExpressibleByIntegerLiteral,
  Hashable,
  CustomDebugStringConvertible,
  Sendable
{
  public var rawValue: Int64

  public init(integerLiteral value: Int64) {
    self.rawValue = value
  }

  public init(rawValue value: Int64) {
    self.rawValue = value
  }

  public var debugDescription: String {
    String(self.rawValue)
  }
}

extension MessageFingerprint: Codable {
  public init(from decoder: any Decoder) throws {
    let container = try decoder.singleValueContainer()
    self.rawValue = try container.decode(Int64.self)
  }

  public func encode(to encoder: any Encoder) throws {
    var container = encoder.singleValueContainer()
    try container.encode(self.rawValue)
  }
}

public extension MessageFingerprint {
  init() {
    self.init(date: Date())
  }

  init(date: Date) {
    let randomPadFactor = 100
    let targetSize = Int8(15)

    let jsTimestamp = Int((date.timeIntervalSince1970 * 1000).rounded())
    let fingerprint = jsTimestamp + Int.random(in: 0 ... randomPadFactor)
    self.rawValue = Int64(fingerprint).crisp_pad(to: targetSize)
  }
}

private extension Int64 {
  func crisp_pad(to length: Int8) -> Int64 {
    let dblSelf = Double(self)
    let currentLength = Int8(log10(dblSelf)) + 1
    if currentLength >= length {
      return self
    }

    let res = dblSelf * pow(10, Double(length - currentLength))
    return Int64(res)
  }
}
