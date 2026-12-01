import TaycanCompanionDomain
import Testing

struct ChargeLightTests {
    @Test func unpluggedIsOff() {
        #expect(ChargeLight.make(plug: .unplugged, phase: nil, isStale: false) == .off)
        #expect(ChargeLight.make(plug: .unplugged, phase: .idle, isStale: false) == .off)
    }

    @Test func pluggedAndIdleIsOn() {
        #expect(ChargeLight.make(plug: .pluggedIn, phase: .idle, isStale: false) == .on)
        #expect(ChargeLight.make(plug: .pluggedIn, phase: .completed, isStale: false) == .on)
        #expect(ChargeLight.make(plug: .pluggedIn, phase: nil, isStale: false) == .on)
    }

    @Test func chargingPulses() {
        let light = ChargeLight.make(plug: .pluggedIn, phase: .charging, isStale: false)
        #expect(light == .charging)
        #expect(light.pulses)
        #expect(ChargeLight.make(plug: .charging, phase: nil, isStale: false) == .charging)
    }

    @Test func staleWinsOverEveryOtherState() {
        for plug in PlugState.allCases {
            #expect(ChargeLight.make(plug: plug, phase: .charging, isStale: true) == .stale)
        }
    }

    @Test func onlyOffIsDark() {
        #expect(!ChargeLight.off.isLit)
        #expect(ChargeLight.on.isLit && ChargeLight.stale.isLit && ChargeLight.charging.isLit)
    }
}
