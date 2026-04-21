import Charts
import SwiftF1Telemetry
import SwiftUI

extension SingleDriverView {
    func speedChart(_ t: TelemetryTrace) -> some View {
        let data = t.speedSeriesByDistance()
        return ChartCard(title: "Speed", unit: "km/h") {
            Chart(Array(data.enumerated()), id: \.offset) { _, p in
                LineMark(x: .value("Distance", p.x), y: .value("Speed", p.y))
                    .foregroundStyle(.cyan)
                    .interpolationMethod(.catmullRom)
                    .lineStyle(StrokeStyle(lineWidth: 1.6))
            }
            .chartYAxis { standardYAxis() }
            .chartXAxis { standardXAxis() }
        }
    }

    func throttleChart(_ t: TelemetryTrace) -> some View {
        let data = t.throttleSeriesByDistance()
        return ChartCard(title: "Throttle", unit: "%") {
            Chart(Array(data.enumerated()), id: \.offset) { _, p in
                LineMark(x: .value("Distance", p.x), y: .value("Throttle", p.y))
                    .foregroundStyle(.orange)
                    .lineStyle(StrokeStyle(lineWidth: 1.6))
            }
            .chartYScale(domain: 0...100)
            .chartYAxis { standardYAxis(count: 4) }
            .chartXAxis { standardXAxis() }
        }
    }

    func brakeChart(_ t: TelemetryTrace) -> some View {
        let data = t.brakeSeriesByDistance()
        return ChartCard(title: "Brake", unit: "on/off") {
            Chart(Array(data.enumerated()), id: \.offset) { _, p in
                LineMark(
                    x: .value("Distance", p.x),
                    y: .value("Brake", p.y ? 1.0 : 0.0)
                )
                .foregroundStyle(.red)
                .interpolationMethod(.stepEnd)
                .lineStyle(StrokeStyle(lineWidth: 1.6))
            }
            .chartYScale(domain: 0...1)
            .chartYAxis {
                AxisMarks(position: .leading, values: [0, 1]) { _ in
                    AxisGridLine(stroke: StrokeStyle(lineWidth: 0.3))
                        .foregroundStyle(.secondary.opacity(0.3))
                    AxisValueLabel().font(.caption2).foregroundStyle(.secondary)
                }
            }
            .chartXAxis { standardXAxis() }
        }
    }

    func gearChart(_ t: TelemetryTrace) -> some View {
        let data = t.gearSeriesByDistance()
        return ChartCard(title: "Gear", unit: "") {
            Chart(Array(data.enumerated()), id: \.offset) { _, p in
                LineMark(x: .value("Distance", p.x), y: .value("Gear", p.y))
                    .foregroundStyle(.blue)
                    .interpolationMethod(.stepEnd)
                    .lineStyle(StrokeStyle(lineWidth: 1.6))
            }
            .chartYAxis { standardYAxis(count: 4) }
            .chartXAxis { standardXAxis() }
        }
    }

    func rpmChart(_ t: TelemetryTrace) -> some View {
        let data = t.rpmSeriesByDistance()
        return ChartCard(title: "RPM", unit: "") {
            Chart(Array(data.enumerated()), id: \.offset) { _, p in
                LineMark(x: .value("Distance", p.x), y: .value("RPM", p.y))
                    .foregroundStyle(.purple)
                    .interpolationMethod(.monotone)
                    .lineStyle(StrokeStyle(lineWidth: 1.6))
            }
            .chartYAxis { standardYAxis(count: 4) }
            .chartXAxis { standardXAxis() }
        }
    }

    func trackMapCard(_ t: TelemetryTrace) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("Track Map").font(.headline)
                Spacer()
            }
            Chart(Array(t.trackMap().enumerated()), id: \.offset) { _, point in
                LineMark(x: .value("X", point.x), y: .value("Y", point.y))
                    .foregroundStyle(.cyan)
                    .interpolationMethod(.catmullRom)
            }
            .chartXAxis(.hidden)
            .chartYAxis(.hidden)
            .chartPlotStyle { plot in
                plot.aspectRatio(1.06, contentMode: .fit)
            }
        }
        .padding(20)
        .appCard(cornerRadius: 24)
    }
}
