import Foundation

@MainActor
final class RingDataStore: ObservableObject {
    @Published private(set) var snapshots: [DailySnapshot] = []
    @Published private(set) var storageError: String?
    private let key = "ring360.dailySnapshots.v1"
    private var fileURL: URL { FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0].appendingPathComponent("Ring360/snapshots.json") }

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
            merged.restingHeartRateDate = snapshot.restingHeartRate != nil ? snapshot.restingHeartRateDate : previous.restingHeartRateDate
            merged.hrvDate = snapshot.hrv != nil ? snapshot.hrvDate : previous.hrvDate
            merged.bloodOxygenDate = snapshot.bloodOxygen != nil ? snapshot.bloodOxygenDate : previous.bloodOxygenDate
            merged.stepsDate = snapshot.steps != nil ? snapshot.stepsDate : previous.stepsDate
            merged.sleepDate = snapshot.sleepMinutes != nil ? snapshot.sleepDate : previous.sleepDate
        }
        snapshots.removeAll { Calendar.current.isDate($0.date, inSameDayAs: snapshot.date) && $0.source == snapshot.source }
        snapshots.append(merged)
        persist()
    }

    private func load() {
        do {
            if FileManager.default.fileExists(atPath: fileURL.path) {
                snapshots = try JSONDecoder().decode([DailySnapshot].self, from: Data(contentsOf: fileURL))
            } else if let legacy = UserDefaults.standard.data(forKey: key) {
                snapshots = try JSONDecoder().decode([DailySnapshot].self, from: legacy)
                try writeSnapshots()
                UserDefaults.standard.removeObject(forKey: key)
            }
        } catch { storageError = "Saved history could not be read. New imports are paused to protect it. Try again or preserve a backup and start fresh." }
    }

    private func persist() {
        do { try writeSnapshots() } catch { storageError = "Unable to save health history. Try again." }
    }

    private func writeSnapshots() throws {
        var directory = fileURL.deletingLastPathComponent()
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        var values = URLResourceValues()
        values.isExcludedFromBackup = true
        try directory.setResourceValues(values)
        try JSONEncoder().encode(snapshots).write(to: fileURL, options: [.atomic, .completeFileProtection])
    }

    func retryStorage() {
        storageError = nil
        load()
    }

    var recoveryFile: URL? {
        FileManager.default.fileExists(atPath: fileURL.path) ? fileURL : nil
    }

    /// Explicitly user-initiated; keep the unreadable file as a recoverable local copy.
    func startFresh() {
        do {
            if FileManager.default.fileExists(atPath: fileURL.path) {
                let backup = fileURL.deletingLastPathComponent().appendingPathComponent("snapshots-backup-\(UUID().uuidString).json")
                try FileManager.default.copyItem(at: fileURL, to: backup)
            } else if let legacy = UserDefaults.standard.data(forKey: key) {
                var directory = fileURL.deletingLastPathComponent()
                try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
                var values = URLResourceValues(); values.isExcludedFromBackup = true; try directory.setResourceValues(values)
                try legacy.write(to: directory.appendingPathComponent("snapshots-backup-\(UUID().uuidString).json"), options: [.atomic, .completeFileProtection])
            }
            snapshots = []
            try writeSnapshots()
            UserDefaults.standard.removeObject(forKey: key)
            storageError = nil
        } catch { storageError = "Could not preserve a backup. Existing data was not cleared." }
    }
}
