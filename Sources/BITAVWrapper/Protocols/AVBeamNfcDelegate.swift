import Foundation

@MainActor
public protocol AVBeamNfcDelegate: AnyObject {
  func didCompleteNfcScan(packageResult: AVBeamPackageResult)
}
