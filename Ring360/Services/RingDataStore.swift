import Foundation

@MainActor
final class RingDataStore: ObservableObject {
    @Published private(set) var snapshots: [DailySnapshot] = []
    @Published private(set) var storageError: String?
    private let key = "ring360.dailySnapshots.v1"

    init() { load() }

    var latest: DailySnapshot? { snapshots.sorted { $0.date > $1.date }.first }
    var today: DailySnapshot? { snapshots.filter { Calendar.current.isDateInToday($0.date) }.sorted { $0.date > $1.date }.first }

    func save(_ snapshot: DailySnapshot) {
        guard storageError == nil else { return }
        guard snapshot.restingHeartRate != nil || snapshot.hrv != nil || snapshot.bloodOxygen != nil || snapshot.temperatureDeviation != nil || snapshot.steps != nil || snapshot.sleepMinutes != nil else { return }
        var merged = snapshot
        if let previous = snapshots.first(where: { Calendar.current.isDate($0.date, inSameDayAs: snapshot.date) && $0.source == snapshot.source }) {
            merged.restingHeartRate = snapshot.restingHeartRate ?? previous.restingHeartRate
            merged.hrv = snapshot.hrv ?? previous.hrv
            merged.bloodOxygen = snapshot.bloodOxygen ?? previous.bloodOxygen
            merged.temperatureDeviation = snapshot.temperatureDeviation ?? previous.temperatureDeviation
            merged.steps = snapshot.steps ?? previous.steps
            merged.sleepMinutes = snapshot.sleepMinutes ?? previous.sleepMinutes
        }
        snapshots.removeAll { Calendar.current.isDate($0.date, inSameDayAs: snapshot.date) && $0.source == snapshot.source }
        snapshots.append(merged)
        persist()
    }

    private func load() {
        guard let data = UserDefaults.standard.data(forKey: key) else { return }
        do { snapshots = try JSONDecoder().decode([DailySnapshot].self, from: data) }
        catch { storageError = "Saved history could not be read. New imports are paused to protect it." }
    }

    private func persist() {
        guard let encoded = try? JSONEncoder().encode(snapshots) else { return }
        UserDefaults.standard.set(encoded, forKey: key)
    }
}
