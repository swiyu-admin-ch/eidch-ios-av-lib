import Foundation
import Testing
@testable import BITAVWrapper
#if canImport(pxlbeam_onboard)
import pxlbeam_onboard
#endif

// MARK: - AVBeamTests

@MainActor
struct AVBeamTests {

  @Test
  func initialStateIsNotInitialized() {
    let sut = AVBeam()

    #expect(sut.state == .notInitialized)
  }

  @Test
  func delegatesCanBeSetOnMainActor() {
    let sut = AVBeam()
    let delegate = MessageDelegateSpy()

    sut.messageDelegate = delegate

    #expect(sut.messageDelegate === delegate)
  }

  #if canImport(pxlbeam_onboard)
  @Test
  func setStateIsVisibleFromAnotherThread() async {
    let sut = AVBeam()

    await Task.detached { sut.setState(.initialized) }.value

    #expect(sut.state == .initialized)
  }

  @Test
  func shutdownResetsStateAndMotionData() throws {
    let sut = AVBeam()
    sut.setState(.initialized)
    sut.startSession(with: PXLBeamWrapper())
    let motionManager = try #require(sut.motionManager)
    sut.motionManager(motionManager, didCollectRecords: [])
    #expect(sut.motionData != nil)

    sut.shutdown()

    #expect(sut.state == .notInitialized)
    #expect(sut.motionData == nil)
    #expect(sut.motionManagerError == nil)
    #expect(sut.motionManager == nil)
  }

  @Test
  func motionCallbacksFromPreviousSessionAreIgnored() throws {
    let sut = AVBeam()
    sut.startSession(with: PXLBeamWrapper())
    let staleManager = try #require(sut.motionManager)

    sut.shutdown()
    sut.startSession(with: PXLBeamWrapper())
    sut.motionManager(staleManager, didCollectRecords: [])
    sut.motionManager(staleManager, didFailWithError: .alreadyCollecting)

    #expect(sut.motionData == nil)
    #expect(sut.motionManagerError == nil)
  }

  @Test
  func motionDataIsClearedWhenCollectionStarts() throws {
    let sut = AVBeam()
    sut.startSession(with: PXLBeamWrapper())
    let motionManager = try #require(sut.motionManager)
    sut.motionManager(motionManager, didCollectRecords: [])
    sut.motionManager(motionManager, didFailWithError: .alreadyCollecting)

    sut.motionManagerDidStartCollecting(MotionManager())
    #expect(sut.motionData != nil)

    sut.motionManagerDidStartCollecting(motionManager)
    #expect(sut.motionData == nil)
    #expect(sut.motionManagerError == nil)
  }

  @Test
  func motionFileUsesCurrentSessionData() throws {
    let sut = AVBeam()
    #expect(sut.motionFile(named: "metadata-scan.json") == nil)

    sut.startSession(with: PXLBeamWrapper())
    try sut.motionManager(#require(sut.motionManager), didCollectRecords: [])

    let file = try #require(sut.motionFile(named: "metadata-scan.json"))
    #expect(file.type == .json)
    #expect(file.description == "metadata-scan.json")
    #expect(file.data == sut.motionData)
  }

  @Test(.timeLimit(.minutes(1)))
  func errorNotificationIsDeliveredOnMainThread() async {
    let sut = AVBeam()
    let spy = MessageDelegateSpy()
    sut.messageDelegate = spy
    nonisolated(unsafe) let proxy = CallbackListenerProxy(sut)

    let (error, isMainThread) = await withCheckedContinuation { continuation in
      spy.onError = { continuation.resume(returning: ($0, Thread.isMainThread)) }
      Task.detached { proxy.errorNotification(EError_CameraFailure) }
    }

    #expect(error == .cameraFailure)
    #expect(isMainThread)
  }

  @Test(.timeLimit(.minutes(1)))
  func statusNotificationIsDeliveredOnMainThread() async {
    let sut = AVBeam()
    let spy = MessageDelegateSpy()
    sut.messageDelegate = spy
    nonisolated(unsafe) let proxy = CallbackListenerProxy(sut)

    let (notification, isMainThread) = await withCheckedContinuation { continuation in
      spy.onNotification = { continuation.resume(returning: ($0, Thread.isMainThread)) }
      Task.detached { proxy.statusNotification(EStatus_Init) }
    }

    #expect(notification == .initialized)
    #expect(isMainThread)
    #expect(sut.state == .initialized)
  }

  @Test
  func sdkMethodsThrowWrapperNotSetWhenNotInitialized() {
    let sut = AVBeam()

    #expect(throws: AVBeamError.wrapperNotSet) { try sut.startCamera() }
    #expect(throws: AVBeamError.wrapperNotSet) { try sut.startFrontCamera() }
    #expect(throws: AVBeamError.wrapperNotSet) { try sut.stopCamera() }
    #expect(throws: AVBeamError.wrapperNotSet) {
      try sut.startScanDocument(config: AVBeamScanDocumentConfig(files: [], scanFrame: .zero, timeout: 0))
    }
  }

  @Test
  func motionCallbacksAreIgnoredWithoutSession() {
    let sut = AVBeam()

    sut.motionManager(MotionManager(), didCollectRecords: [])
    sut.motionManager(MotionManager(), didFailWithError: .alreadyCollecting)

    #expect(sut.motionData == nil)
    #expect(sut.motionManagerError == nil)
  }
  #endif
}

// MARK: - MessageDelegateSpy

@MainActor
private final class MessageDelegateSpy: AVBeamMessageDelegate {
  var onError: ((AVBeamError) -> Void)?
  var onNotification: ((AVBeamNotification) -> Void)?

  func didReceiveError(error: AVBeamError) {
    onError?(error)
  }

  func didReceiveNotification(notification: AVBeamNotification) {
    onNotification?(notification)
  }
}
