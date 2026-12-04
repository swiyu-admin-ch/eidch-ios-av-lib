import Foundation

extension DispatchQueue {
  static func asyncOnMainActor(_ block: @escaping @Sendable @MainActor () -> Void) {
    DispatchQueue.main.async {
      MainActor.assumeIsolated(block)
    }
  }
}
