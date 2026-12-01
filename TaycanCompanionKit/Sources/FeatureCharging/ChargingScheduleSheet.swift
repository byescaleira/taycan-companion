import FeatureCore
import SwiftUI
import TaycanCompanionDesignSystem
import TaycanCompanionDomain

struct ChargingScheduleSheet: View {
    @Environment(ChargingModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    @State private var draft: ScheduleDraft?

    var body: some View {
        NavigationStack {
            Form {
                if let binding = Binding($draft) {
                    ChargingScheduleFields(draft: binding)
                }
            }
            .navigationTitle(Text("Schedule"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        guard let draft else { return }
                        Task {
                            if await model.saveSchedule(draft) { dismiss() }
                        }
                    }
                    .disabled(draft == nil || model.isSending || model.scheduleSaveBlocker != nil)
                }
            }
        }
        .onAppear {
            if draft == nil { draft = model.makeDraft() }
        }
    }
}

private struct ChargingScheduleFields: View {
    @Environment(ChargingModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    @Binding var draft: ScheduleDraft

    var body: some View {
        Section {
            DatePicker(
                "Departure", selection: $draft.departure, displayedComponents: .hourAndMinute)
            Stepper(
                value: $draft.limit, in: ChargeLimit.minimum...ChargeLimit.maximum,
                step: ChargeLimit.step
            ) {
                LabeledContent("Charge limit") {
                    Text(Double(draft.limit) / 100, format: .percent)
                }
            }
        } footer: {
            VStack(alignment: .leading, spacing: .spaceS) {
                Text(model.estimateText(for: draft)).foregroundStyle(.companion)
                if let warning = model.warning(for: draft) {
                    Label {
                        Text(warning)
                    } icon: {
                        Image(systemName: "exclamationmark.triangle")
                            .foregroundStyle(Color.conceptWarning)
                            .accessibilityHidden(true)
                    }
                }
                if let blocker = model.scheduleSaveBlocker {
                    Text(blocker)
                } else if let error = model.scheduleErrorText {
                    Text(error).foregroundStyle(Color.conceptError)
                }
            }
        }
        if model.hasSchedule {
            Section {
                Button("Remove schedule", role: .destructive) {
                    Task {
                        if await model.removeSchedule() { dismiss() }
                    }
                }
                .disabled(model.isSending || model.scheduleSaveBlocker != nil)
            }
        }
    }
}
