import Foundation

@MainActor
final class RingDataStore: ObservableObject {
    @Published private(set) var snapshots: [DailySnapshot] = []
    private let key = "ring360.dailySnapshots.v1"

    init() { load() }

    var latest: DailySnapshot? { snapshots.sorted { $0.date > $1.date }.first }

    func save(_ snapshot: DailySnapshot) {
        guard snapshot.restingHeartRate != nil || snapshot.hrv != nil || snapshot.bloodOxygen != nil || snapshot.temperatureDeviation != nil || snapshot.steps != nil || snapshot.sleepMinutes != nil else { return }
        snapshots.removeAll { Calendar.current.isDate($0.date, inSameDayAs: snapshot.date) }
        snapshots.append(snapshot)
        persist()
    }

    private func load() {
        guard let data = UserDefaults.standard.data(forKey: key),
              let decoded = try? JSONDecoder().decode([DailySnapshot].self, from: data) else { return }
        snapshots = decoded
    }

    private func persist() {
        guard let encoded = try? JSONEncoder().encode(snapshots) else { return }
        UserDefaults.standard.set(encoded, forKey: key)
    }
}
