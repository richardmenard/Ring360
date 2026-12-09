import Foundation

/// A provenance flag prevents estimates or preview values from being presented as sensor readings.
enum MeasurementSource: String, Codable, CaseIterable {
    case ring, healthKit, estimated, sample

    var displayName: String {
        switch self { case .ring: return "Ring measurement"; case .healthKit: return "HealthKit"; case .estimated: return "Estimated"; case .sample: return "Sample data" }
    }

    init(from decoder: Decoder) throws {
        let value = try decoder.singleValueContainer().decode(String.self)
        switch value {
        case "ring", "Ring measurement": self = .ring
        case "healthKit", "HealthKit": self = .healthKit
        case "estimated", "Estimated": self = .estimated
        case "sample", "Sample data": self = .sample
        default: throw DecodingError.dataCorruptedError(in: try decoder.singleValueContainer(), debugDescription: "Unknown measurement source")
        }
    }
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
    var restingHeartRateDate: Date?
    var hrvDate: Date?
    var bloodOxygenDate: Date?
    var stepsDate: Date?
    var sleepDate: Date?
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
