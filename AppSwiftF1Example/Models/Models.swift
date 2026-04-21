import Foundation
import SwiftF1Telemetry
import SwiftUI

// MARK: - Query Models

struct TelemetryQuery: Equatable {
    var year: Int?
    var event: EventDescriptor?
    var session: SessionDescriptor?
    var driver: DriverDescriptor?
}

struct ComparisonQuery: Equatable {
    var year: Int?
    var event: EventDescriptor?
    var session: SessionDescriptor?
    var referenceDriver: DriverDescriptor?
    var comparedDriver: DriverDescriptor?
}

// MARK: - Result Models

struct SingleDriverResult {
    let metadata: SessionMetadata
    let lap: Lap
    let telemetry: TelemetryTrace
}

struct ComparisonResult {
    let metadata: SessionMetadata
    let referenceLap: Lap
    let comparedLap: Lap
    let comparison: TelemetryComparison
}

// MARK: - Chart Data

struct DriverPoint: Identifiable {
    let id: Int
    let distance: Double
    let value: Double
    let driver: String
}

// MARK: - Discovery Presentation

extension EventDescriptor {
    var displayName: String {
        location.isEmpty ? name : "\(name) (\(location))"
    }
}

extension SessionDescriptor {
    var displayName: String {
        "\(sessionType.rawValue) • \(name)"
    }

    var compactName: String {
        "\(sessionType.rawValue) • \(name)"
    }
}

extension DriverDescriptor {
    var displayName: String {
        let fallback = "Driver"
        let first = firstName?.capitalized ?? ""
        let last = (lastName?.uppercased()).flatMap { $0.isEmpty ? nil : $0 } ?? ""
        let combined = "\(first) \(last)".trimmingCharacters(in: .whitespaces)
        let full = combined.isEmpty ? (fullName ?? fallback) : combined
        if let teamName, !teamName.isEmpty {
            return "#\(driverNumber) \(full) · \(teamName)"
        }
        return "#\(driverNumber) \(full)"
    }

    var preferredIdentifier: String {
        if let lastName, !lastName.isEmpty {
            return lastName
        }
        return driverNumber
    }

    var compactName: String {
        let first = firstName?.capitalized ?? ""
        let last = (lastName?.uppercased()).flatMap { $0.isEmpty ? nil : $0 } ?? ""
        let combined = "\(first) \(last)".trimmingCharacters(in: .whitespaces)
        if !combined.isEmpty {
            return combined
        }
        if let fullName, !fullName.isEmpty {
            return fullName
        }
        return "Driver \(driverNumber)"
    }
}
