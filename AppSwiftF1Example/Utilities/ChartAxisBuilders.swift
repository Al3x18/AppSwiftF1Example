import Charts
import SwiftUI

func standardYAxis(count: Int = 5) -> some AxisContent {
    AxisMarks(position: .leading, values: .automatic(desiredCount: count)) { _ in
        AxisGridLine(stroke: StrokeStyle(lineWidth: 0.3))
            .foregroundStyle(.secondary.opacity(0.3))
        AxisValueLabel().font(.caption2).foregroundStyle(.secondary)
    }
}

func standardXAxis() -> some AxisContent {
    AxisMarks(values: .automatic(desiredCount: 5)) { _ in
        AxisGridLine(stroke: StrokeStyle(lineWidth: 0.3))
            .foregroundStyle(.secondary.opacity(0.3))
        AxisValueLabel().font(.caption2).foregroundStyle(.secondary)
    }
}
