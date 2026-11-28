import TaycanCompanionDomain
import Testing

struct StateOfChargeTests {
    @Test(arguments: [(-5, 0), (0, 0), (78, 78), (100, 100), (130, 100)])
    func percentStaysBetweenZeroAndOneHundred(input: Int, expected: Int) {
        #expect(StateOfCharge(percent: input).percent == expected)
    }

    @Test(arguments: [(0, true), (18, true), (20, true), (21, false), (100, false)])
    func lowBatteryIsTwentyPercentOrLess(percent: Int, isLow: Bool) {
        #expect(StateOfCharge(percent: percent).isLow == isLow)
    }

    @Test func fractionFeedsTheBar() {
        #expect(StateOfCharge(percent: 78).fraction == 0.78)
    }
}
