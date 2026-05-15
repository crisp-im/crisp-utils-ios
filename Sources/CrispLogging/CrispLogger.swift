import Foundation
import os

public let log = CrispLogger()

public final class CrispLogger: Sendable {
  private let loggingQueue = DispatchQueue(label: "im.crisp.logger")

  private let lock = UnfairLock()
  private nonisolated(unsafe) var logLevel = LogLevel.debug
  private nonisolated(unsafe) var handlers = [any LogHandler]()

  fileprivate init() {}

  public func debug(
    _ message: @autoclosure () -> Any,
    file: StaticString = #fileID,
    function: StaticString = #function,
    line: UInt = #line,
  ) {
    _log(level: .debug, message: message, file: file, function: function, line: line)
  }

  public func info(
    _ message: @autoclosure () -> Any,
    file: StaticString = #fileID,
    function: StaticString = #function,
    line: UInt = #line,
  ) {
    _log(level: .info, message: message, file: file, function: function, line: line)
  }

  public func warn(
    _ message: @autoclosure () -> Any,
    file: StaticString = #fileID,
    function: StaticString = #function,
    line: UInt = #line,
  ) {
    _log(level: .warn, message: message, file: file, function: function, line: line)
  }

  public func error(
    _ message: @autoclosure () -> Any,
    file: StaticString = #fileID,
    function: StaticString = #function,
    line: UInt = #line,
  ) {
    _log(level: .error, message: message, file: file, function: function, line: line)
  }

  public func error(
    _ error: any Error,
    file: StaticString = #fileID,
    function: StaticString = #function,
    line: UInt = #line,
  ) {
    let (logLevel, handlers) = self.lock.locked {
      (self.logLevel, self.handlers)
    }

    guard logLevel <= .error else {
      return
    }

    let timestamp = Date()
    self.loggingQueue.async {
      for handler in handlers {
        handler.logError(error, timestamp: timestamp, file: file, function: function, line: line)
      }
    }
  }
}

public extension CrispLogger {
  func addLogHandler(_ handler: any LogHandler) {
    self.lock.locked {
      self.handlers.append(handler)
    }
  }

  func setLogLevel(_ level: LogLevel) {
    self.lock.locked {
      self.logLevel = level
    }
  }
}

private extension CrispLogger {
  func _log(
    level: LogLevel,
    message: () -> Any,
    file: StaticString,
    function: StaticString,
    line: UInt,
  ) {
    let (logLevel, handlers) = self.lock.locked {
      (self.logLevel, self.handlers)
    }

    guard logLevel <= level else {
      return
    }

    let timestamp = Date()
    let message = String(describing: message())

    self.loggingQueue.async {
      for handler in handlers {
        handler.log(
          level: level,
          message: message,
          timestamp: timestamp,
          file: file,
          function: function,
          line: line,
        )
      }
    }
  }
}

// swiftlint:disable:next no_unchecked_sendable
private final class UnfairLock: @unchecked Sendable {
  private let lock: os_unfair_lock_t

  init() {
    self.lock = .allocate(capacity: 1)
    self.lock.initialize(to: os_unfair_lock())
  }

  deinit {
    self.lock.deinitialize(count: 1)
    self.lock.deallocate()
  }

  func locked<T>(_ body: () -> T) -> T {
    os_unfair_lock_lock(self.lock)
    defer { os_unfair_lock_unlock(self.lock) }
    return body()
  }
}
