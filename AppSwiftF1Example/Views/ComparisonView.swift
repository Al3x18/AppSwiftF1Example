import Charts
import SwiftF1Telemetry
import SwiftUI

struct ComparisonView: View {
    @State private var vm = ComparisonViewModel()

    let refColor = Color.cyan
    let cmpColor = Color.orange

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                querySection
                StatusCard(isLoading: vm.isBusy, errorMessage: vm.errorMessage)

                if let r = vm.result {
                    headerCard(r)
                    statsGrid(r)
                    speedOverlayChart(r.comparison)
                    deltaChart(r.comparison)
                    throttleOverlayChart(r.comparison)
                    brakeOverlayChart(r.comparison)
                }

                CacheFooter(client: vm.client)
            }
            .padding(.horizontal)
            .padding(.bottom, 40)
        }
        .background(Color(uiColor: .systemGroupedBackground).ignoresSafeArea())
        .navigationTitle("Comparison")
        .toolbarTitleDisplayMode(.large)
        .task {
            await vm.bootstrapDiscoveryIfNeeded()
        }
    }
}

// MARK: - Query

private extension ComparisonView {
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
                    title: "Driver A",
                    selectionText: vm.query.referenceDriver?.compactName ?? "Select driver",
                    isDisabled: vm.drivers.isEmpty
                ) {
                    ForEach(vm.drivers, id: \.self) { driver in
                        Button(driver.displayName) {
                            vm.query.referenceDriver = driver
                        }
                    }
                }
                QueryMenuField(
                    title: "Driver B",
                    selectionText: vm.query.comparedDriver?.compactName ?? "Select driver",
                    isDisabled: vm.drivers.isEmpty
                ) {
                    ForEach(vm.drivers, id: \.self) { driver in
                        Button(driver.displayName) {
                            vm.query.comparedDriver = driver
                        }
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

            Button {
                Task { await vm.load() }
            } label: {
                HStack(spacing: 8) {
                    if vm.isBusy { ProgressView().controlSize(.small) }
                    Text(vm.isLoading ? "Loading…" : "Compare Fastest Laps")
                        .fontWeight(.semibold)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
            }
            .buttonStyle(.borderedProminent)
            .tint(.cyan)
            .disabled(vm.isBusy || !vm.canCompare)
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

extension ComparisonView {
    func headerCard(_ r: ComparisonResult) -> some View {
        VStack(spacing: 12) {
            VStack(spacing: 4) {
                Text(r.metadata.officialName)
                    .font(.title3.weight(.bold))
                    .multilineTextAlignment(.center)
                Text("\(r.metadata.circuitName) • \(vm.query.session?.sessionType.rawValue ?? "—")")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            Divider()

            HStack {
                VStack(spacing: 4) {
                    Text("#\(r.referenceLap.driverNumber)")
                        .font(.title2.weight(.bold))
                        .foregroundStyle(refColor)
                    Text(F1Formatter.lapTime(r.referenceLap.lapTime))
                        .font(.subheadline.monospacedDigit())
                }

                Spacer()

                VStack(spacing: 2) {
                    Text("GAP")
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(.secondary)
                    Text(F1Formatter.delta(r.comparison.finalDelta))
                        .font(.headline.monospacedDigit().weight(.bold))
                }

                Spacer()

                VStack(spacing: 4) {
                    Text("#\(r.comparedLap.driverNumber)")
                        .font(.title2.weight(.bold))
                        .foregroundStyle(cmpColor)
                    Text(F1Formatter.lapTime(r.comparedLap.lapTime))
                        .font(.subheadline.monospacedDigit())
                }
            }
            .padding(.horizontal, 8)
        }
        .padding(20)
        .appCard(cornerRadius: 24)
    }

    func statsGrid(_ r: ComparisonResult) -> some View {
        let refSpd = r.comparison.referenceSpeedSeriesByDistance()
        let cmpSpd = r.comparison.comparedSpeedSeriesByDistance()

        return LazyVGrid(
            columns: [.init(.flexible(), spacing: 12), .init(.flexible())],
            spacing: 12
        ) {
            StatChip(title: "Top Speed", value: F1Formatter.speed(refSpd.map(\.y).max()),
                     driver: "#\(r.referenceLap.driverNumber)", color: refColor)
            StatChip(title: "Top Speed", value: F1Formatter.speed(cmpSpd.map(\.y).max()),
                     driver: "#\(r.comparedLap.driverNumber)", color: cmpColor)
            StatChip(title: "Avg Speed", value: F1Formatter.speed(F1Formatter.avg(refSpd.map(\.y))),
                     driver: "#\(r.referenceLap.driverNumber)", color: refColor)
            StatChip(title: "Avg Speed", value: F1Formatter.speed(F1Formatter.avg(cmpSpd.map(\.y))),
                     driver: "#\(r.comparedLap.driverNumber)", color: cmpColor)
        }
    }
}
