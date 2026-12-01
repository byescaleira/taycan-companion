import Testing

@testable import FeatureVehicle

struct VehicleStageTests {
    @Test(arguments: ["Paint", "car_body_01", "CarPaint_Metal", "BODY"])
    func paintableNames(name: String) {
        #expect(VehicleStage.isPaintable(name))
    }

    @Test(arguments: ["Wheel_FL", "Glass", "Interior", ""])
    func otherPartsKeepTheirColor(name: String) {
        #expect(!VehicleStage.isPaintable(name))
    }
}
