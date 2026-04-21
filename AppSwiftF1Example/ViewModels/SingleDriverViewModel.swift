import Foundation
import Observation
import SwiftF1Telemetry

@MainActor
@Observable
final class SingleDriverViewModel {
    var query = TelemetryQuery()
    var isLoading = false
    var isDiscovering = false
    var result: SingleDriverResult?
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

    var canLoadTelemetry: Bool {
        query.year != nil && query.event != nil && query.session != nil && query.driver != nil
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
            query.driver = nil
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
            query.driver = nil
        } catch {
            errorMessage = String(describing: error)
        }
    }

    func reloadSessions() async {
        guard let year = query.year, let event = query.event else {
            sessions = []
            drivers = []
            query.session = nil
            query.driver = nil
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
            query.driver = nil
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
            query.driver = nil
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
            drivers = fetched.sorted { lhs, rhs in
                (Int(lhs.driverNumber) ?? .max) < (Int(rhs.driverNumber) ?? .max)
            }
            query.driver = nil
        } catch {
            errorMessage = String(describing: error)
        }
    }

    func load() async {
        guard
            let year = query.year,
            let event = query.event,
            let sessionDescriptor = query.session,
            let driver = query.driver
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

            guard let lap = try await session.fastestLap(driver: driver.preferredIdentifier) else {
                throw SingleDriverError.noLap(driver.preferredIdentifier)
            }

            let telemetry = try await session.telemetry(for: lap)

            result = SingleDriverResult(
                metadata: session.metadata,
                lap: lap,
                telemetry: telemetry
            )
        } catch {
            errorMessage = String(describing: error)
        }

        isLoading = false
    }

    private enum SingleDriverError: LocalizedError {
        case noLap(String)
        var errorDescription: String? {
            switch self {
            case .noLap(let d): "No valid fastest lap found for driver #\(d)."
            }
        }
    }
}
