import SwiftUI
import Charts

struct ContentView: View {
    @EnvironmentObject private var ring: RingManager
    @EnvironmentObject private var health: HealthStore
    @EnvironmentObject private var data: RingDataStore
    @State private var confirmStartFresh = false
    @State private var importing = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    header
                    scoreGrid
                    measurements
                    history
                    deviceStatus
                    connection
                    disclaimer
                }.padding()
            }
            .background(Color.black.ignoresSafeArea())
            .navigationTitle("Ring360")
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
        .tint(.mint)
    }

    private var history: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Resting heart rate history").font(.title2.bold())
            let points = data.snapshots.filter { $0.restingHeartRate != nil }.sorted { $0.date < $1.date }
            if points.isEmpty {
                Text("Import Health data on multiple days to see a trend.").font(.subheadline).foregroundStyle(.secondary)
            } else {
                Chart(points) { point in
                    if let value = point.restingHeartRate {
                        LineMark(x: .value("Date", point.date, unit: .day), y: .value("Heart rate", value))
                        PointMark(x: .value("Date", point.date, unit: .day), y: .value("Heart rate", value))
                    }
                }.frame(height: 160)
                Text("Daily snapshots · bpm · HealthKit or other labeled source").font(.caption).foregroundStyle(.secondary)
            }
        }.padding().background(.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 20))
    }

    private var deviceStatus: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Label("Ring 4 · Not connected", systemImage: "circle.circle")
                    .font(.title2.bold())
                Spacer()
                Text("Black · Size 11").font(.caption).foregroundStyle(.secondary)
            }
            MeasurementRow(name: "Battery", value: ring.batteryPercent.map { "\($0)%" } ?? "Unavailable")
            MeasurementRow(name: "Firmware version", value: ring.firmwareVersion ?? "Unavailable")
            Text("Battery and firmware readings require a tested ring connection. No readings have been received yet.")
                .font(.footnote).foregroundStyle(.secondary)
        }
        .padding().background(.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 20))
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(Date.now.formatted(.dateTime.weekday(.wide).month().day()))
                .font(.subheadline).foregroundStyle(.secondary)
            Text("Your baseline")
                .font(.largeTitle.bold())
        }
    }

    private var scoreGrid: some View {
        let latest = data.today
        return LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
            ScoreTile(card: ScoreCard(title: "Readiness", score: nil, subtitle: "Not available", isEstimated: true))
            ScoreTile(card: ScoreCard(title: "Recovery", score: nil, subtitle: "Not available", isEstimated: true))
            ScoreTile(card: ScoreCard(title: "Resilience", score: nil, subtitle: "Not available", isEstimated: true))
            ScoreTile(card: ScoreCard(title: "Sleep", score: latest?.sleepMinutes.map { min(100, Int(Double($0) / 480 * 100)) }, subtitle: "Duration-based estimate", isEstimated: true))
        }
    }

    private var measurements: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Measurements").font(.title2.bold())
            MeasurementRow(name: "Resting heart rate", value: dated(data.today?.restingHeartRate.map { "\(Int($0)) bpm" }, data.today?.restingHeartRateDate))
            MeasurementRow(name: "HRV (SDNN)", value: dated(data.today?.hrv.map { "\(Int($0)) ms" }, data.today?.hrvDate))
            MeasurementRow(name: "Blood oxygen", value: dated(data.today?.bloodOxygen.map { String(format: "%.0f%%", $0) }, data.today?.bloodOxygenDate))
            MeasurementRow(name: "Temperature", value: data.today?.temperatureDeviation.map { String(format: "%+.1f°", $0) } ?? "No data")
            MeasurementRow(name: "Steps today", value: dated(data.today?.steps.map(String.init), data.today?.stepsDate))
            MeasurementRow(name: "Sleep (noon-to-noon)", value: dated(data.today?.sleepMinutes.map { "\($0 / 60)h \($0 % 60)m" }, data.today?.sleepDate))
            if let latest = data.today { Text("Source: \(latest.source.displayName) · dates show sample or query time; older imports may lack dates.").font(.caption).foregroundStyle(.secondary) }
            if let error = data.storageError {
                Text(error).font(.footnote).foregroundStyle(.orange)
                Button("Retry storage") { data.retryStorage() }
                if let file = data.recoveryFile { ShareLink("Export saved file", item: file) }
                Button("Start fresh…") { confirmStartFresh = true }
            }
            Button("Import from HealthKit") { Task { importing = true; defer { importing = false }; if await health.requestAuthorization() { data.save(await health.importToday()) } } }.buttonStyle(.bordered).disabled(data.storageError != nil || importing)
            .alert("Start fresh?", isPresented: $confirmStartFresh) {
                Button("Cancel", role: .cancel) { }
                Button("Preserve backup and start fresh", role: .destructive) { data.startFresh() }
            } message: { Text("The existing history will be preserved in a local backup. The dashboard will start empty.") }
            if let message = health.authorizationMessage { Text(message).font(.footnote).foregroundStyle(.secondary) }
        }
        .padding().background(.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 20))
    }

    private func dated(_ value: String?, _ date: Date?) -> String {
        guard let value else { return "No data" }
        guard let date else { return "\(value) · date unknown" }
        return "\(value) · \(date.formatted(date: .abbreviated, time: .shortened))"
    }

    private var connection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Ring connection").font(.title2.bold())
            Text(statusText).foregroundStyle(.secondary)
            Button("Scan nearby Bluetooth devices") { ring.scan() }.buttonStyle(.borderedProminent)
            Button("Stop scan") { ring.stopScanning() }.buttonStyle(.bordered)
            if !ring.discoveredNames.isEmpty {
                Text("Found: \(ring.discoveredNames.joined(separator: ", "))").font(.footnote).foregroundStyle(.secondary)
            }
            Text("Direct Oura synchronization is not enabled until protocol compatibility is tested on this iPhone.")
                .font(.footnote).foregroundStyle(.orange)
        }
        .padding().background(.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 20))
    }

    private var statusText: String {
        switch ring.state { case .idle: return "Not scanning"; case .unavailable: return "Bluetooth unavailable"; case .scanning: return "Scanning (read-only)"; case .discovered(let name): return "Discovered \(name)"; case .connected(let name): return "Connected to \(name)"; case .error(let message): return message }
    }

    private var disclaimer: some View { Text("Ring360 keeps local snapshots on this device. Scores are independent estimates, not medical advice or Oura scores. Sample and estimated data are always labeled.").font(.footnote).foregroundStyle(.secondary) }
}

private struct ScoreTile: View {
    let card: ScoreCard
    var body: some View { VStack(alignment: .leading, spacing: 12) { Text(card.title).foregroundStyle(.secondary); Text(card.score.map(String.init) ?? "—").font(.system(size: 42, weight: .bold, design: .rounded)); Text(card.subtitle).font(.caption).foregroundStyle(card.isEstimated ? .orange : .secondary) }.frame(maxWidth: .infinity, alignment: .leading).padding().background(.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 20)) }
}
private struct MeasurementRow: View { let name: String; let value: String; var body: some View { HStack { Text(name); Spacer(); Text(value).foregroundStyle(.secondary) }.font(.subheadline) } }
