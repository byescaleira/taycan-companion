import FeatureCore
import SwiftUI
import TaycanCompanionDesignSystem

struct FlagsSection: View {
    @Environment(\.featureFlags) private var flags

    var body: some View {
        #if DEBUG
            if let flags {
                Section {
                    ForEach(FeatureFlag.allCases) { flag in
                        Toggle(
                            flag.title,
                            isOn: Binding(
                                get: { flags.isOn(flag) }, set: { flags.override(flag, $0) }))
                    }
                    Button {
                        for flag in FeatureFlag.allCases { flags.override(flag, nil) }
                    } label: {
                        IconRow(
                            "Restore Defaults", symbol: "arrow.uturn.backward",
                            color: .companion)
                    }
                } footer: {
                    Text("Flags change only this device. Only shown in development builds.")
                        .foregroundStyle(.companion)
                }
            }
        #endif
    }
}
