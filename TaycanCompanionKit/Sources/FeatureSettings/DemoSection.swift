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
        } header: {
            Text("Demo")
        } footer: {
            Text("Simulates the car's connection. No data leaves this device.")
        }
    }
}
