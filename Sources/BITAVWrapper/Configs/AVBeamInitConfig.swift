import Foundation

public struct AVBeamInitConfig: Sendable {

  // MARK: Lifecycle

  public init(
    consoleLog: LogLevel = .debug,
    fileLog: LogLevel = .none,
    appId: String,
    errors: [AVBeamError: AVBeamPackageErrorType]? = [:],
    requiresSecurityCheck: Bool = false)
  {
    self.fileLog = fileLog
    self.consoleLog = consoleLog
    self.appId = appId
    self.errors = errors
    self.requiresSecurityCheck = requiresSecurityCheck
  }

  // MARK: Internal

  let fileLog: LogLevel
  let consoleLog: LogLevel
  let appId: String
  let errors: [AVBeamError: AVBeamPackageErrorType]?
  let requiresSecurityCheck: Bool

  var sdkErrorTypeList: [Int: Int]? {
    errors.map { Dictionary(uniqueKeysWithValues: $0.map { ($0.key.rawValue, $0.value.rawValue) }) }
  }
}
