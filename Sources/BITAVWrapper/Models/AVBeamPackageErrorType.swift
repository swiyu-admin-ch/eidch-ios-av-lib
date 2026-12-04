public enum AVBeamPackageErrorType: Int, Codable, Sendable {
  case none = 0, retrySave, retry

  public init?(_ error: Int) {
    self.init(rawValue: error)
  }
}
