import Charts
import SwiftF1Telemetry
import SwiftUI

extension ComparisonView {
    func speedOverlayChart(_ c: TelemetryComparison) -> some View {
        let ref = "#\(c.reference.driverNumber)"
        let cmp = "#\(c.compared.driverNumber)"
        let pts = F1Formatter.overlayPoints(
            c.referenceSpeedSeriesByDistance(),
            c.comparedSpeedSeriesByDistance(),
            ref, cmp
        )

        return ChartCard(title: "Speed Overlay", unit: "km/h") {
            Chart(pts) { p in
                LineMark(
                    x: .value("Distance", p.distance),
                    y: .value("Speed", p.value),
                    series: .value("Driver", p.driver)
                )
                .foregroundStyle(by: .value("Driver", p.driver))
                .interpolationMethod(.catmullRom)
                .lineStyle(StrokeStyle(lineWidth: 1.6))
            }
            .chartForegroundStyleScale([ref: refColor, cmp: cmpColor])
            .chartLegend(position: .top, alignment: .trailing)
            .chartYAxis { standardYAxis() }
            .chartXAxis { standardXAxis() }
        }
    }

    func deltaChart(_ c: TelemetryComparison) -> some View {
        let delta = c.deltaSeriesByDistance()
        let cmpLabel = "#\(c.compared.driverNumber)"

        return ChartCard(title: "Delta Time", unit: "sec") {
            Chart {
                RuleMark(y: .value("Zero", 0))
                    .foregroundStyle(.secondary.opacity(0.4))
                    .lineStyle(StrokeStyle(lineWidth: 0.8, dash: [5, 3]))

                ForEach(Array(delta.enumerated()), id: \.offset) { _, p in
                    AreaMark(
                        x: .value("Dist", p.x),
                        yStart: .value("Base", 0),
                        yEnd: .value("Delta", p.y)
                    )
                    .foregroundStyle(.cyan.opacity(0.18))

                    LineMark(x: .value("Dist", p.x), y: .value("Delta", p.y))
                        .foregroundStyle(.cyan)
                        .lineStyle(StrokeStyle(lineWidth: 1.6))
                }
            }
            .chartYAxis { standardYAxis(count: 4) }
            .chartXAxis { standardXAxis() }
            .overlay(alignment: .topLeading) {
                VStack(alignment: .leading, spacing: 1) {
                    Text("+ = \(cmpLabel) slower")
                        .foregroundStyle(.red.opacity(0.6))
                    Text("− = \(cmpLabel) ahead")
                        .foregroundStyle(.green.opacity(0.6))
                }
                .font(.caption2.weight(.medium))
                .padding(8)
            }
        }
    }

    func throttleOverlayChart(_ c: TelemetryComparison) -> some View {
        let ref = "#\(c.reference.driverNumber)"
        let cmp = "#\(c.compared.driverNumber)"
        let pts = F1Formatter.overlayPoints(
            c.referenceThrottleSeriesByDistance(),
            c.comparedThrottleSeriesByDistance(),
            ref, cmp
        )

        return ChartCard(title: "Throttle Overlay", unit: "%") {
            Chart(pts) { p in
                LineMark(
                    x: .value("Dist", p.distance),
                    y: .value("Throttle", p.value),
                    series: .value("Driver", p.driver)
                )
                .foregroundStyle(by: .value("Driver", p.driver))
                .lineStyle(StrokeStyle(lineWidth: 1.6))
            }
            .chartForegroundStyleScale([ref: refColor, cmp: cmpColor])
            .chartLegend(position: .top, alignment: .trailing)
            .chartYScale(domain: 0...100)
            .chartYAxis { standardYAxis(count: 4) }
            .chartXAxis { standardXAxis() }
        }
    }

    func brakeOverlayChart(_ c: TelemetryComparison) -> some View {
        let refLabel = "#\(c.reference.driverNumber)"
        let cmpLabel = "#\(c.compared.driverNumber)"

        let refBrake = c.referenceBrakeSeriesByDistance()
        let cmpBrake = c.comparedBrakeSeriesByDistance()

        var pts: [DriverPoint] = []
        for (i, p) in refBrake.enumerated() {
            pts.append(DriverPoint(id: i, distance: p.x, value: p.y ? 100 : 0, driver: refLabel))
        }
        for (i, p) in cmpBrake.enumerated() {
            pts.append(DriverPoint(
                id: i + refBrake.count,
                distance: p.x,
                value: p.y ? 100 : 0,
                driver: cmpLabel
            ))
        }

        return ChartCard(title: "Brake Overlay", unit: "%") {
            Chart(pts) { p in
                LineMark(
                    x: .value("Dist", p.distance),
                    y: .value("Brake", p.value),
                    series: .value("Driver", p.driver)
                )
                .foregroundStyle(by: .value("Driver", p.driver))
                .interpolationMethod(.stepEnd)
                .lineStyle(StrokeStyle(lineWidth: 1.6))
            }
            .chartForegroundStyleScale([refLabel: refColor, cmpLabel: cmpColor])
            .chartLegend(position: .top, alignment: .trailing)
            .chartYScale(domain: 0...100)
            .chartYAxis {
                AxisMarks(position: .leading, values: [0, 50, 100]) { _ in
                    AxisGridLine(stroke: StrokeStyle(lineWidth: 0.3))
                        .foregroundStyle(.secondary.opacity(0.3))
                    AxisValueLabel().font(.caption2).foregroundStyle(.secondary)
                }
            }
            .chartXAxis {
                AxisMarks(values: .automatic(desiredCount: 5)) { value in
                    AxisGridLine(stroke: StrokeStyle(lineWidth: 0.3))
                        .foregroundStyle(.secondary.opacity(0.3))
                    AxisValueLabel {
                        if let d = value.as(Double.self) {
                            Text("\(Int(d)) m")
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
        }
    }
}
