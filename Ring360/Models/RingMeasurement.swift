import Foundation

/// A provenance flag prevents estimates or preview values from being presented as sensor readings.
enum MeasurementSource: String, Codable, CaseIterable {
    case ring = "Ring measurement"
    case healthKit = "HealthKit"
    case estimated = "Estimated"
    case sample = "Sample data"
}

struct DailySnapshot: Codable, Identifiable {
    let id: UUID
    let date: Date
    var restingHeartRate: Double?
    var hrv: Double?
    var bloodOxygen: Double?
    var temperatureDeviation: Double?
    var steps: Int?
    var sleepMinutes: Int?
    var source: MeasurementSource

    init(date: Date = .now, restingHeartRate: Double? = nil, hrv: Double? = nil, bloodOxygen: Double? = nil, temperatureDeviation: Double? = nil, steps: Int? = nil, sleepMinutes: Int? = nil, source: MeasurementSource) {
        self.id = UUID()
        self.date = date
        self.restingHeartRate = restingHeartRate
        self.hrv = hrv
        self.bloodOxygen = bloodOxygen
        self.temperatureDeviation = temperatureDeviation
        self.steps = steps
        self.sleepMinutes = sleepMinutes
        self.source = source
    }
}

struct ScoreCard: Identifiable {
    let id = UUID()
    let title: String
    let score: Int?
    let subtitle: String
    let isEstimated: Bool
}
