import CoreMotion
import Foundation
import Observation

@MainActor
public protocol TiltSource: AnyObject {
    func start(_ handler: @escaping @MainActor (SIMD2<Float>) -> Void)
    func stop()
}

@MainActor @Observable
public final class DeviceTilt {
    nonisolated public static let smoothing: Float = 0.2
    nonisolated public static let rate: TimeInterval = 1.0 / 30.0

    public private(set) var angle = SIMD2<Float>.zero
    public private(set) var isRunning = false
    @ObservationIgnored private let source: any TiltSource

    public init(source: any TiltSource = MotionTiltSource()) {
        self.source = source
    }

    public func start() {
        guard !isRunning else { return }
        isRunning = true
        source.start { [weak self] raw in self?.receive(raw) }
    }

    public func stop() {
        guard isRunning else { return }
        isRunning = false
        source.stop()
        angle = .zero
    }

    public func update(isAllowed: Bool) {
        if isAllowed { start() } else { stop() }
    }

    func receive(_ raw: SIMD2<Float>) {
        angle = Self.smoothed(previous: angle, next: raw)
    }

    nonisolated public static func smoothed(previous: SIMD2<Float>, next: SIMD2<Float>)
        -> SIMD2<Float>
    {
        let clamped = next.clamped(
            lowerBound: SIMD2(repeating: -1), upperBound: SIMD2(repeating: 1))
        return previous + (clamped - previous) * smoothing
    }
}

@MainActor
public final class MotionTiltSource: TiltSource {
    private let manager = CMMotionManager()
    private let queue = OperationQueue()

    public init() {}

    public func start(_ handler: @escaping @MainActor (SIMD2<Float>) -> Void) {
        guard manager.isDeviceMotionAvailable else { return }
        manager.deviceMotionUpdateInterval = DeviceTilt.rate
        manager.startDeviceMotionUpdates(to: queue) { motion, _ in
            guard let gravity = motion?.gravity else { return }
            let value = SIMD2(Float(gravity.x), Float(-gravity.y - 1))
            Task { @MainActor in handler(value) }
        }
    }

    public func stop() {
        manager.stopDeviceMotionUpdates()
    }
}
