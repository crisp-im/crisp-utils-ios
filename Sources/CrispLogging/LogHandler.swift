import Foundation

@frozen public enum LogLevel: Int, Sendable {
  case debug
  case info
  case warn
  case error
}

extension LogLevel: Comparable {
  public static func < (lhs: Self, rhs: Self) -> Bool {
    lhs.rawValue < rhs.rawValue
  }
}

public protocol LogHandler: Sendable {
  func log(
    level: LogLevel,
    message: String,
    timestamp: Date,
    file: StaticString,
    function: StaticString,
    line: UInt,
  )

  func logError(
    _ error: any Error,
    timestamp: Date,
    file: StaticString,
    function: StaticString,
    line: UInt,
  )
}
