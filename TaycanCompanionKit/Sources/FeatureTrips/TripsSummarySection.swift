import Charts
import SwiftUI
import TaycanCompanionDesignSystem

struct TripsSummarySection: View {
    @Environment(TripsModel.self) private var model
    let display: TripsDisplay

    var body: some View {
        Section {
            VStack(alignment: .leading, spacing: .spaceM) {
                VStack(alignment: .leading, spacing: .space2XS) {
                    Text("Last 30 days")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                    Text(display.average)
                        .font(.amountTitle)
                    Text(display.totals)
                        .foregroundStyle(.secondary)
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(display.accessibilityLabel)
                if display.rows.contains(where: { $0.consumption != nil }) {
                    TripsChart(display: display)
                }
            }
            .padding(.vertical, .spaceS)
        } footer: {
            if let footer = model.footer {
                Text(footer)
            }
        }
    }
}

private struct TripsChart: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let display: TripsDisplay

    var body: some View {
        Chart {
            ForEach(Array(display.rows.reversed().enumerated()), id: \.element.id) { index, row in
                if let value = row.consumption {
                    BarMark(x: .value("Trip", index), y: .value("Consumption", value))
                        .foregroundStyle(Color.conceptPrimary)
                }
            }
            if let average = display.averageValue {
                RuleMark(y: .value("Average", average))
                    .foregroundStyle(Color.conceptContrastHigh)
                    .lineStyle(StrokeStyle(lineWidth: .spaceHairline, dash: [.space2XS]))
            }
        }
        .chartXAxis(.hidden)
        .frame(height: .chartHeight)
        .transaction { if reduceMotion { $0.animation = nil } }
        .accessibilityChartDescriptor(TripsChartDescriptor(display: display))
    }
}

struct TripsChartDescriptor: AXChartDescriptorRepresentable {
    let display: TripsDisplay

    func makeChartDescriptor() -> AXChartDescriptor {
        let rows = display.rows.reversed().filter { $0.consumption != nil }
        let values = rows.compactMap(\.consumption)
        let xAxis = AXCategoricalDataAxisDescriptor(
            title: String(appLocalized: "Trip"), categoryOrder: rows.map(\.title))
        let yAxis = AXNumericDataAxisDescriptor(
            title: display.unit, range: 0...(values.max() ?? 1), gridlinePositions: []
        ) { value in value.formatted(.number.precision(.fractionLength(1))) }
        let series = AXDataSeriesDescriptor(
            name: String(appLocalized: "Consumption"), isContinuous: false,
            dataPoints: rows.map {
                AXDataPoint(x: $0.title, y: $0.consumption ?? 0, label: $0.date)
            })
        return AXChartDescriptor(
            title: String(appLocalized: "Consumption"), summary: display.accessibilityLabel,
            xAxis: xAxis, yAxis: yAxis, additionalAxes: [], series: [series])
    }
}
