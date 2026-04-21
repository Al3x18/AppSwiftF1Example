import Charts
import SwiftF1Telemetry
import SwiftUI

struct SingleDriverView: View {
    @State private var vm = SingleDriverViewModel()

    let accentColor = Color.cyan

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                querySection
                StatusCard(isLoading: vm.isBusy, errorMessage: vm.errorMessage)

                if let r = vm.result {
                    headerCard(r)
                    statsRow(r)
                    speedChart(r.telemetry)
                    throttleChart(r.telemetry)
                    brakeChart(r.telemetry)
                    gearChart(r.telemetry)
                    rpmChart(r.telemetry)
                    trackMapCard(r.telemetry)
                }

                CacheFooter(client: vm.client)
            }
            .padding(.horizontal)
            .padding(.bottom, 40)
        }
        .background(Color(uiColor: .systemGroupedBackground).ignoresSafeArea())
        .navigationTitle("Single Driver")
        .toolbarTitleDisplayMode(.large)
        .task {
            await vm.bootstrapDiscoveryIfNeeded()
        }
    }
}

// MARK: - Query

private extension SingleDriverView {
    var querySection: some View {
        VStack(alignment: .leading, spacing: 14) {
            Label("Session Query", systemImage: "magnifyingglass")
                .font(.headline)

            HStack(spacing: 12) {
                QueryMenuField(
                    title: "Year",
                    selectionText: vm.query.year.map(String.init) ?? "Select year",
                    isDisabled: vm.years.isEmpty
                ) {
                    ForEach(vm.years, id: \.self) { year in
                        Button(String(year)) {
                            vm.query.year = year
                        }
                    }
                }
                QueryMenuField(
                    title: "Event",
                    selectionText: vm.query.event?.name ?? "Select event",
                    isDisabled: vm.events.isEmpty
                ) {
                    ForEach(vm.events, id: \.self) { event in
                        Button(event.displayName) {
                            vm.query.event = event
                        }
                    }
                }
            }

            HStack(spacing: 12) {
                QueryMenuField(
                    title: "Driver",
                    selectionText: vm.query.driver?.compactName ?? "Select driver",
                    isDisabled: vm.drivers.isEmpty
                ) {
                    ForEach(vm.drivers, id: \.self) { driver in
                        Button(driver.displayName) {
                            vm.query.driver = driver
                        }
                    }
                }
                QueryMenuField(
                    title: "Session",
                    selectionText: vm.query.session?.compactName ?? "Select session",
                    isDisabled: vm.sessions.isEmpty
                ) {
                    ForEach(vm.sessions, id: \.self) { session in
                        Button(session.displayName) {
                            vm.query.session = session
                        }
                    }
                }
            }

            Button {
                Task { await vm.load() }
            } label: {
                HStack(spacing: 8) {
                    if vm.isBusy { ProgressView().controlSize(.small) }
                    Text(vm.isLoading ? "Loading…" : "Load Fastest Lap")
                        .fontWeight(.semibold)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
            }
            .buttonStyle(.borderedProminent)
            .tint(.cyan)
            .disabled(vm.isBusy || !vm.canLoadTelemetry)
        }
        .padding(20)
        .appCard(cornerRadius: 24)
        .onChange(of: vm.query.year) { _, _ in
            Task { await vm.reloadEvents() }
        }
        .onChange(of: vm.query.event) { _, _ in
            Task { await vm.reloadSessions() }
        }
        .onChange(of: vm.query.session) { _, _ in
            Task { await vm.reloadDrivers() }
        }
    }
}

// MARK: - Header & Stats

extension SingleDriverView {
    @ViewBuilder
    func headerCard(_ r: SingleDriverResult) -> some View {
        let surname = vm.query.driver?.lastName?.uppercased() ?? "N/A"

        VStack(spacing: 8) {
            Text(r.metadata.officialName)
                .font(.title3.weight(.bold))
                .multilineTextAlignment(.center)
            Text("\(r.metadata.circuitName) • #\(r.lap.driverNumber) \(surname) • Lap \(r.lap.lapNumber)")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(20)
        .appCard(cornerRadius: 24)
    }

    func statsRow(_ r: SingleDriverResult) -> some View {
        let speeds = r.telemetry.speedSeriesByDistance().map(\.y)

        return LazyVGrid(
            columns: [.init(.flexible(), spacing: 12), .init(.flexible())],
            spacing: 12
        ) {
            StatChip(title: "Lap Time", value: F1Formatter.lapTime(r.lap.lapTime),
                     driver: "#\(r.lap.driverNumber)", color: accentColor)
            StatChip(title: "Top Speed", value: F1Formatter.speed(speeds.max()),
                     driver: "#\(r.lap.driverNumber)", color: .green)
            StatChip(title: "Avg Speed", value: F1Formatter.speed(F1Formatter.avg(speeds)),
                     driver: "#\(r.lap.driverNumber)", color: .orange)
            StatChip(title: "Samples", value: "\(r.telemetry.samples.count)",
                     driver: "#\(r.lap.driverNumber)", color: .purple)
        }
    }
}
