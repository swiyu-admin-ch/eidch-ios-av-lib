import Foundation
import os
import SwiftUI
import UIKit

// Entry point class for AVBeam

// MARK: - AVBeam

public final class AVBeam: AVBeamProtocol {

  public init() {}

  // MARK: Public

  @MainActor public weak var messageDelegate: (any AVBeamMessageDelegate)?
  @MainActor public weak var scanDocumentDelegate: (any AVBeamScanDocumentDelegate)?
  @MainActor public weak var recordDocumentDelegate: (any AVBeamRecordDocumentDelegate)?
  @MainActor public weak var captureFaceDelegate: (any AVBeamCaptureFaceDelegate)?
  @MainActor public weak var nfcDelegate: (any AVBeamNfcDelegate)?

  nonisolated(unsafe) public var state = AVBeamState.notInitialized

  public func initialize(using config: AVBeamInitConfig) throws  {
    DispatchQueue.main.async { [weak self] in
      MainActor.assumeIsolated {
        self?.messageDelegate?.didReceiveNotification(notification: .initialized)
      }
    }
  }

  @MainActor
  public func getGLView(width: Int, height: Int) -> UIView  {
    UIView()
  }

  public func startCamera() throws  {
    // no-op
  }

  public func startFrontCamera() throws  {
    // no-op
  }

  public func stopCamera() throws  {
    // no-op
  }

  public func startScanDocument(config: AVBeamScanDocumentConfig) throws  {
    // no-op
  }

  public func stopScanDocument()  {
    // no-op
  }

  public func startCaptureFace(config: AVBeamCaptureFaceConfig) throws  {
    // no-op
  }

  public func stopCaptureFace()  {
    // no-op
  }

  public func startNfcScan(config: AVBeamScanNfcConfig) throws  {
    // no-op
  }

  public func stopNfcScan()  {
    // no-op
  }

  public func startRecordDocument(config: AVBeamRecordDocumentConfig) throws  {
    // no-op
  }

  public func stopRecordDocument()  {
    // no-op
  }

  public func shutdown()  {
    // no-op
  }

  public func notifySecondScan()  {
    // no-op
  }
  
}

// MARK: MotionManagerDelegate

extension AVBeam: MotionManagerDelegate {
  func motionManager(_ manager: MotionManager, didFailWithError error: MotionManagerError) {}
  func motionManager(_ manager: MotionManager, didCollectRecords records: [MotionRecord]) {}
}
