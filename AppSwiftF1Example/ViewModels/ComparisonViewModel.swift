import Foundation
import Observation
import SwiftF1Telemetry

@MainActor
@Observable
final class ComparisonViewModel {
    var query = ComparisonQuery()
    var isLoading = false
    var isDiscovering = false
    var result: ComparisonResult?
    var errorMessage: String?
    var years: [Int] = []
    var events: [EventDescriptor] = []
    var sessions: [SessionDescriptor] = []
    var drivers: [DriverDescriptor] = []

    let client: F1Client

    init() {
        var config = F1Client.Configuration.default
        config.cacheMode = .minimum
        self.client = F1Client(configuration: config)
    }

    var isBusy: Bool {
        isLoading || isDiscovering
    }

    var canCompare: Bool {
        query.year != nil &&
        query.event != nil &&
        query.session != nil &&
        query.referenceDriver != nil &&
        query.comparedDriver != nil
    }

    func bootstrapDiscoveryIfNeeded() async {
        guard years.isEmpty else { return }
        await reloadYears()
    }

    func reloadYears() async {
        isDiscovering = true
        errorMessage = nil
        defer { isDiscovering = false }

        do {
            let fetched = try await client.availableYears().sorted()
            years = fetched
            query.year = nil
            events = []
            sessions = []
            drivers = []
        } catch {
            errorMessage = String(describing: error)
        }
    }

    func reloadEvents() async {
        guard let year = query.year else {
            events = []
            sessions = []
            drivers = []
            query.event = nil
            query.session = nil
            query.referenceDriver = nil
            query.comparedDriver = nil
            return
        }

        isDiscovering = true
        errorMessage = nil
        defer { isDiscovering = false }

        do {
            let fetched = try await client.availableEvents(in: year)
            events = fetched
            query.event = nil
            sessions = []
            drivers = []
            query.session = nil
            query.referenceDriver = nil
            query.comparedDriver = nil
        } catch {
            errorMessage = String(describing: error)
        }
    }

    func reloadSessions() async {
        guard let year = query.year, let event = query.event else {
            sessions = []
            drivers = []
            query.session = nil
            query.referenceDriver = nil
            query.comparedDriver = nil
            return
        }

        isDiscovering = true
        errorMessage = nil
        defer { isDiscovering = false }

        do {
            let fetched = try await client.availableSessions(in: year, event: event.name)
            sessions = fetched
            query.session = nil
            drivers = []
            query.referenceDriver = nil
            query.comparedDriver = nil
        } catch {
            errorMessage = String(describing: error)
        }
    }

    func reloadDrivers() async {
        guard
            let year = query.year,
            let event = query.event,
            let session = query.session
        else {
            drivers = []
            query.referenceDriver = nil
            query.comparedDriver = nil
            return
        }

        isDiscovering = true
        errorMessage = nil
        defer { isDiscovering = false }

        do {
            let fetched = try await client.availableDrivers(
                in: year,
                event: event.name,
                session: session.sessionType
            )
            let sorted = fetched.sorted { lhs, rhs in
                (Int(lhs.driverNumber) ?? .max) < (Int(rhs.driverNumber) ?? .max)
            }
            drivers = sorted
            query.referenceDriver = nil
            query.comparedDriver = nil
        } catch {
            errorMessage = String(describing: error)
        }
    }

    func load() async {
        guard
            let year = query.year,
            let event = query.event,
            let sessionDescriptor = query.session,
            let ref = query.referenceDriver,
            let cmp = query.comparedDriver
        else { return }

        isLoading = true
        errorMessage = nil
        result = nil

        do {
            let session = try await client.session(
                year: year,
                meeting: event.name,
                session: sessionDescriptor.sessionType
            )

            let comparison = try await session.compareFastestLaps(
                referenceDriver: ref.preferredIdentifier,
                comparedDriver: cmp.preferredIdentifier
            )

            guard let refLap = try await session.fastestLap(driver: ref.preferredIdentifier) else {
                throw CompError.noLap(ref.preferredIdentifier)
            }
            guard let cmpLap = try await session.fastestLap(driver: cmp.preferredIdentifier) else {
                throw CompError.noLap(cmp.preferredIdentifier)
            }

            result = ComparisonResult(
                metadata: session.metadata,
                referenceLap: refLap,
                comparedLap: cmpLap,
                comparison: comparison
            )
        } catch {
            errorMessage = String(describing: error)
        }

        isLoading = false
    }

    private enum CompError: LocalizedError {
        case noLap(String)
        var errorDescription: String? {
            switch self {
            case .noLap(let driver): "No valid fastest lap found for driver #\(driver)."
            }
        }
    }
}
