import TaycanCompanionDesignSystem
import Testing

struct LightBarModelTests {
    @Test func seventyEightPercentWithTheEightyLimit() {
        let model = LightBarModel.make(fraction: 0.78, limit: 0.8)
        #expect(model.count == 40)
        #expect(model.lit == 31)
        #expect(model.limitIndex == 31)
    }

    @Test(arguments: [(0.0, 0), (1.0, 40), (Double.nan, 0), (-0.2, 0), (1.4, 40)])
    func litSegmentsStayInRange(fraction: Double, lit: Int) {
        #expect(LightBarModel.make(fraction: fraction, limit: nil).lit == lit)
    }

    @Test func noLimitMeansNoMarker() {
        #expect(LightBarModel.make(fraction: 0.5, limit: nil).limitIndex == nil)
        #expect(LightBarModel.make(fraction: 0.5, limit: 0).limitIndex == nil)
        #expect(LightBarModel.make(fraction: 0.5, limit: 1).limitIndex == 39)
    }

    @Test func pulseOnlyTouchesLitSegments() {
        #expect(LightBarModel.pulse(at: 0.8, segment: 35, lit: 31) == 0)
        #expect(LightBarModel.pulse(at: 0.8, segment: 3, lit: 0) == 0)
        let peaks = (0..<31).map { LightBarModel.pulse(at: 0.8, segment: $0, lit: 31) }
        #expect(peaks.contains { $0 > 0.5 })
        #expect(peaks.allSatisfy { $0 >= 0 && $0 <= 1 })
    }

    @Test func pulseRepeatsEveryPeriod() {
        let first = LightBarModel.pulse(at: 0.4, segment: 10, lit: 31)
        let next = LightBarModel.pulse(at: 0.4 + LightBarModel.pulsePeriod, segment: 10, lit: 31)
        #expect(abs(first - next) < 0.0001)
    }
}
