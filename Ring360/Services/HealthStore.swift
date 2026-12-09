import Foundation
import HealthKit

@MainActor
final class HealthStore: ObservableObject {
    private let store = HKHealthStore()
    @Published var authorizationMessage: String?

    func requestAuthorization() async -> Bool {
        guard HKHealthStore.isHealthDataAvailable() else {
            authorizationMessage = "Health data is unavailable on this device."
            return false
        }
        let read: Set<HKObjectType> = [
            HKQuantityType(.heartRate), HKQuantityType(.restingHeartRate), HKQuantityType(.heartRateVariabilitySDNN),
            HKQuantityType(.oxygenSaturation), HKQuantityType(.stepCount),
            HKCategoryType(.sleepAnalysis), HKQuantityType(.appleSleepingWristTemperature)
        ]
        do {
            try await store.requestAuthorization(toShare: [], read: read)
            authorizationMessage = "HealthKit access requested."
            return true
        } catch {
            authorizationMessage = error.localizedDescription
            return false
        }
    }

    func importToday() async -> DailySnapshot {
        async let heart = latest(.restingHeartRate, unit: HKUnit.count().unitDivided(by: .minute()))
        async let hrv = latest(.heartRateVariabilitySDNN, unit: .secondUnit(with: .milli))
        async let oxygen = latest(.oxygenSaturation, unit: .percent())
        async let steps = stepCount()
        async let sleep = sleepMinutes()
        let (heartValue, hrvValue, oxygenValue, stepValue, sleepValue) = await (heart, hrv, oxygen, steps, sleep)
        return DailySnapshot(restingHeartRate: heartValue, hrv: hrvValue, bloodOxygen: oxygenValue.map { $0 * 100 }, steps: stepValue, sleepMinutes: sleepValue, source: .healthKit)
    }

    private func latest(_ identifier: HKQuantityTypeIdentifier, unit: HKUnit) async -> Double? {
        let type = HKQuantityType(identifier)
        let start = Calendar.current.date(byAdding: .day, value: -1, to: .now)!
        let predicate = HKQuery.predicateForSamples(withStart: start, end: .now)
        return await withCheckedContinuation { continuation in
            let query = HKSampleQuery(sampleType: type, predicate: predicate, limit: 1, sortDescriptors: [NSSortDescriptor(key: HKSampleSortIdentifierEndDate, ascending: false)]) { _, samples, _ in
                continuation.resume(returning: (samples?.first as? HKQuantitySample)?.quantity.doubleValue(for: unit))
            }
            store.execute(query)
        }
    }

    private func stepCount() async -> Int? {
        let type = HKQuantityType(.stepCount)
        let predicate = HKQuery.predicateForSamples(withStart: Calendar.current.startOfDay(for: .now), end: .now)
        return await withCheckedContinuation { continuation in
            let query = HKStatisticsQuery(quantityType: type, quantitySamplePredicate: predicate, options: .cumulativeSum) { _, result, _ in
                continuation.resume(returning: result?.sumQuantity().map { Int($0.doubleValue(for: .count())) })
            }
            store.execute(query)
        }
    }

    private func sleepMinutes() async -> Int? {
        let type = HKCategoryType(.sleepAnalysis)
        let start = Calendar.current.date(byAdding: .hour, value: -24, to: .now)!
        let predicate = HKQuery.predicateForSamples(withStart: start, end: .now)
        return await withCheckedContinuation { continuation in
            let query = HKSampleQuery(sampleType: type, predicate: predicate, limit: HKObjectQueryNoLimit, sortDescriptors: nil) { _, samples, _ in
                let asleep: Set<Int> = [HKCategoryValueSleepAnalysis.asleepUnspecified.rawValue, HKCategoryValueSleepAnalysis.asleepCore.rawValue, HKCategoryValueSleepAnalysis.asleepDeep.rawValue, HKCategoryValueSleepAnalysis.asleepREM.rawValue]
                let intervals = (samples as? [HKCategorySample] ?? []).filter { asleep.contains($0.value) }.map { (max($0.startDate, start), min($0.endDate, Date.now)) }.filter { $0.1 > $0.0 }.sorted { $0.0 < $1.0 }
                guard var current = intervals.first else { continuation.resume(returning: nil); return }
                var seconds: TimeInterval = 0
                for interval in intervals.dropFirst() {
                    if interval.0 <= current.1 { current.1 = max(current.1, interval.1) }
                    else { seconds += current.1.timeIntervalSince(current.0); current = interval }
                }
                seconds += current.1.timeIntervalSince(current.0)
                continuation.resume(returning: Int(seconds / 60))
            }
            store.execute(query)
        }
    }
}
