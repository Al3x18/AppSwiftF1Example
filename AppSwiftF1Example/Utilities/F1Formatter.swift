import Foundation
import SwiftF1Telemetry

enum F1Formatter {
    static func lapTime(_ t: TimeInterval?) -> String {
        guard let t else { return "—" }
        let m = Int(t) / 60
        let s = t - Double(m * 60)
        return String(format: "%d:%06.3f", m, s)
    }

    static func delta(_ d: TimeInterval?) -> String {
        guard let d else { return "—" }
        return String(format: "%@%.3f s", d >= 0 ? "+" : "", d)
    }

    static func speed(_ v: Double?) -> String {
        guard let v else { return "—" }
        return String(format: "%.1f km/h", v)
    }

    static func avg(_ values: [Double]) -> Double? {
        values.isEmpty ? nil : values.reduce(0, +) / Double(values.count)
    }

    static func overlayPoints(
        _ ref: [ChartPoint<Double>],
        _ cmp: [ChartPoint<Double>],
        _ refLabel: String,
        _ cmpLabel: String
    ) -> [DriverPoint] {
        ref.enumerated().map {
            DriverPoint(id: $0.offset, distance: $0.element.x, value: $0.element.y, driver: refLabel)
        }
        + cmp.enumerated().map {
            DriverPoint(id: $0.offset + ref.count, distance: $0.element.x, value: $0.element.y, driver: cmpLabel)
        }
    }
}
