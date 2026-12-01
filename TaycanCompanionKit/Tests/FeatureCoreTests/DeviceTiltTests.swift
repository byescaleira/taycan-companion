import FeatureCore
import Testing

@MainActor
final class FakeTiltSource: TiltSource {
    private(set) var starts = 0
    private(set) var stops = 0
    private var handler: (@MainActor (SIMD2<Float>) -> Void)?

    func start(_ handler: @escaping @MainActor (SIMD2<Float>) -> Void) {
        starts += 1
        self.handler = handler
    }

    func stop() {
        stops += 1
        handler = nil
    }

    func send(_ value: SIMD2<Float>) {
        handler?(value)
    }
}

@MainActor
struct DeviceTiltTests {
    @Test func smoothsTowardTheReading() {
        let next = DeviceTilt.smoothed(previous: .zero, next: SIMD2(1, 0.5))
        #expect(abs(next.x - 0.2) < 0.0001)
        #expect(abs(next.y - 0.1) < 0.0001)
    }

    @Test func clampsToOne() {
        let next = DeviceTilt.smoothed(previous: SIMD2(1, -1), next: SIMD2(5, -5))
        #expect(next == SIMD2(1, -1))
    }

    @Test func startAndStopAreIdempotent() {
        let source = FakeTiltSource()
        let tilt = DeviceTilt(source: source)
        tilt.start()
        tilt.start()
        #expect(source.starts == 1)
        source.send(SIMD2(1, 0))
        #expect(tilt.angle.x > 0)
        tilt.stop()
        tilt.stop()
        #expect(source.stops == 1)
        #expect(tilt.angle == .zero)
    }

    @Test func disallowedStopsTheSensor() {
        let source = FakeTiltSource()
        let tilt = DeviceTilt(source: source)
        tilt.update(isAllowed: true)
        #expect(tilt.isRunning)
        tilt.update(isAllowed: false)
        #expect(!tilt.isRunning)
        #expect(source.stops == 1)
    }
}
