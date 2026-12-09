import Foundation

enum WellnessScoring {
    /// Transparent local heuristic. This is not a clinical measurement or an Oura-derived score.
    static func readiness(for snapshot: DailySnapshot?) -> Int? {
        guard let snapshot else { return nil }
        var values: [Double] = []
        if let hrv = snapshot.hrv { values.append(min(100, max(0, hrv * 1.6))) }
        if let rhr = snapshot.restingHeartRate { values.append(min(100, max(0, 115 - rhr))) }
        if let sleep = snapshot.sleepMinutes { values.append(min(100, max(0, Double(sleep) / 480 * 100))) }
        return values.isEmpty ? nil : Int(values.reduce(0, +) / Double(values.count))
    }

    static func recovery(for snapshot: DailySnapshot?) -> Int? { readiness(for: snapshot).map { max(0, min(100, $0 - 3)) } }

    static func resilience(history: [DailySnapshot]) -> Int? {
        let scores = history.sorted { $0.date < $1.date }.suffix(7).compactMap { readiness(for: $0) }
        guard !scores.isEmpty else { return nil }
        return Int(Double(scores.reduce(0, +)) / Double(scores.count))
    }
}
