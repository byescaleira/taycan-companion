import Foundation

extension SettingsModel {
    public func loadDemo(speed: DemoSpeed, vehicles: [DemoVehicle]) {
        setDemoState(speed: speed, vehicles: vehicles)
    }

    public func setSpeed(_ speed: DemoSpeed) {
        guard speed != self.speed else { return }
        setDemoState(speed: speed, vehicles: demoVehicles)
        onSpeedChange(speed)
    }

    public func setCharger(_ charger: DemoCharger, for id: String) {
        guard let index = demoVehicles.firstIndex(where: { $0.id == id }),
            demoVehicles[index].charger != charger
        else { return }
        var vehicles = demoVehicles
        vehicles[index].charger = charger
        setDemoState(speed: speed, vehicles: vehicles)
        onChargerChange(charger, id)
    }
}
