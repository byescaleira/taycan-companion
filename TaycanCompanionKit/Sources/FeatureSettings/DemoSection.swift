import SwiftUI
import TaycanCompanionDesignSystem

struct DemoSection: View {
    @Environment(SettingsModel.self) private var settings

    var body: some View {
        @Bindable var settings = settings
        Section {
            Picker(selection: $settings.network) {
                ForEach(DemoNetwork.allCases) { Text($0.title).tag($0) }
            } label: {
                IconRow(
                    "Network", symbol: "antenna.radiowaves.left.and.right", color: .conceptPrimary)
            }
            ForEach(settings.demoVehicles) { vehicle in
                Picker(
                    selection: Binding(
                        get: { vehicle.charger },
                        set: { settings.setCharger($0, for: vehicle.id) })
                ) {
                    ForEach(DemoCharger.allCases) { Text($0.title).tag($0) }
                } label: {
                    IconRow(
                        verbatim: vehicle.chargerLabel, symbol: "powerplug", color: .conceptPrimary)
                }
            }
            Picker(
                selection: Binding(get: { settings.speed }, set: { settings.setSpeed($0) })
            ) {
                ForEach(DemoSpeed.allCases) { Text($0.title).tag($0) }
            } label: {
                IconRow("Speed", symbol: "hare", color: .conceptPrimary)
            }
        } header: {
            Text("Demo")
        } footer: {
            Text(
                "Simulates the car's connection, the charger and time. Fast charges 60 times faster so you can watch a whole session. No data leaves this device."
            )
            .foregroundStyle(.companion)
        }
    }
}
