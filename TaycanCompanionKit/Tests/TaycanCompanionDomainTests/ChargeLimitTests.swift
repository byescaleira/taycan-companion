import TaycanCompanionDomain
import Testing

struct ChargeLimitTests {
    @Test(arguments: [(49, 50), (50, 50), (52, 50), (53, 55), (80, 80), (100, 100), (101, 100)])
    func limitStaysBetweenFiftyAndOneHundredInStepsOfFive(input: Int, expected: Int) {
        #expect(ChargeLimit(percent: input).percent == expected)
    }

    @Test func defaultLimitIsEightyPercent() {
        #expect(ChargeLimit.default.percent == 80)
    }

    @Test(arguments: [(45, false), (50, true), (82, false), (85, true), (105, false)])
    func onlyStepsOfFiveInRangeAreValid(percent: Int, isValid: Bool) {
        #expect(ChargeLimit.isValid(percent) == isValid)
    }
}
