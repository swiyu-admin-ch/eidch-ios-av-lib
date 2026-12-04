import CoreMotion

public typealias SendableDeviceMotionHandler = @Sendable (CMDeviceMotion?, (any Error)?) -> Void

// MARK: - MotionDataProvider

public protocol MotionDataProvider {
  var isDeviceMotionAvailable: Bool { get }
  var deviceMotionUpdateInterval: TimeInterval { get set }
  func startDeviceMotionUpdates(to queue: OperationQueue, withHandler handler: @escaping SendableDeviceMotionHandler)
  func stopDeviceMotionUpdates()
}

// MARK: - CMMotionManager + MotionDataProvider

extension CMMotionManager: MotionDataProvider {}
