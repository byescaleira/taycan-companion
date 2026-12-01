import Testing

@testable import FeatureVehicle

struct VehicleStageTests {
    @Test(arguments: ["Paint", "car_body_01", "CarPaint_Metal", "BODY", "Object_15", "Object_47"])
    func paintableNames(name: String) {
        #expect(VehicleStage.isPaintable(name))
    }

    @Test(arguments: ["Wheel_FL", "Glass", "Interior", "", "Object_25", "Object_49"])
    func otherPartsKeepTheirColor(name: String) {
        #expect(!VehicleStage.isPaintable(name))
    }
}
