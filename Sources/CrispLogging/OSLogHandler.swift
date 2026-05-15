import Foundation
import os

public struct OSLogHandler: LogHandler {
  private let logger: Logger

  public init(label: String) {
    self.logger = Logger(subsystem: label, category: "")
  }

  public func log(
    level: LogLevel,
    message: String,
    timestamp _: Date,
    file _: StaticString,
    function _: StaticString,
    line _: UInt,
  ) {
    self.logger.log(level: level.osLogType, "\(message, privacy: .public)")
  }

  public func logError(
    _ error: any Error,
    timestamp _: Date,
    file: StaticString,
    function: StaticString,
    line: UInt,
  ) {
    #if DEBUG
      self.logger.error(
        """
        \(error.localizedDescription, privacy: .public) \
        (\((file.description as NSString).lastPathComponent, privacy: .public)/\
        \(function.description, privacy: .public):\(line, privacy: .public))
        """,
      )
    #else
      self.logger.error("\(error.localizedDescription, privacy: .public)")
    #endif
  }
}

private extension LogLevel {
  var osLogType: OSLogType {
    switch self {
    case .debug:
      .debug
    case .info:
      .info
    case .warn:
      .default
    case .error:
      .error
    }
  }
}
