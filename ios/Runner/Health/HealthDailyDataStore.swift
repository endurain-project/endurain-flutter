import Foundation
import HealthKit

/// A night whose heart rate is asked for, as the HealthKit sources with these
/// bundle ids measured it.
struct HealthNight: Equatable, Sendable {
    let sources: Set<String>
    let start: Date
    let end: Date
}

/// The heart rate of a night, in beats per minute.
struct HealthNightHeartRate: Equatable, Sendable {
    let average: Double
    let lowest: Double
    let highest: Double
}

/// The daily health data `HealthDailyDataChannel` reads.
protocol HealthDailyDataStore: Sendable {
    /// The step total of each local day from `start` to `end`, both the start
    /// of a day and both included, as HealthKit counts it: once where the
    /// iPhone and the Apple Watch counted the same steps. A day without steps
    /// is left out.
    func stepTotals(from start: Date, through end: Date) async throws -> [Date: Int]

    /// The heart rate of each night, or nil where its sources measured none.
    func heartRates(of nights: [HealthNight]) async throws -> [HealthNightHeartRate?]

    /// When the oldest sample of `type` starts, or nil when there is none.
    func earliestSampleStart(of type: HKSampleType) async throws -> Date?

    /// Where the history the user lets Endurain read begins, per type that has
    /// a limit (iOS 27 limited history access).
    func readableHistoryStarts() async throws -> [Date]
}

/// `HealthDailyDataStore` over HealthKit.
struct HealthKitDailyDataStore: HealthDailyDataStore {
    let healthStore: HKHealthStore

    func stepTotals(from start: Date, through end: Date) async throws -> [Date: Int] {
        let calendar = HealthDay.calendar
        guard let after = calendar.date(byAdding: .day, value: 1, to: end) else { return [:] }
        let query = HKStatisticsCollectionQueryDescriptor(
            predicate: .quantitySample(
                type: HKQuantityType(.stepCount),
                predicate: HKQuery.predicateForSamples(withStart: start, end: after)
            ),
            options: .cumulativeSum,
            anchorDate: start,
            // A calendar day, which is 23 or 25 hours when the clocks change.
            intervalComponents: DateComponents(calendar: calendar, day: 1)
        )
        let days = try await query.result(for: healthStore)
        var totals: [Date: Int] = [:]
        days.enumerateStatistics(from: start, to: end) { day, _ in
            guard let sum = day.sumQuantity() else { return }
            totals[day.startDate] = Int(sum.doubleValue(for: .count()).rounded())
        }
        return totals
    }

    func heartRates(of nights: [HealthNight]) async throws -> [HealthNightHeartRate?] {
        let type = HKQuantityType(.heartRate)
        let sources = try await HKSourceQueryDescriptor(
            predicate: .quantitySample(type: type)
        ).result(for: healthStore)
        var heartRates: [HealthNightHeartRate?] = []
        for night in nights {
            let matching = Set(sources.filter { night.sources.contains($0.bundleIdentifier) })
            heartRates.append(
                matching.isEmpty ? nil : try await heartRate(of: type, in: night, from: matching)
            )
        }
        return heartRates
    }

    private func heartRate(
        of type: HKQuantityType,
        in night: HealthNight,
        from sources: Set<HKSource>
    ) async throws -> HealthNightHeartRate? {
        let query = HKStatisticsQueryDescriptor(
            predicate: .quantitySample(
                type: type,
                predicate: NSCompoundPredicate(andPredicateWithSubpredicates: [
                    HKQuery.predicateForSamples(withStart: night.start, end: night.end),
                    HKQuery.predicateForObjects(from: sources),
                ])
            ),
            options: [.discreteAverage, .discreteMin, .discreteMax]
        )
        let statistics: HKStatistics?
        do {
            statistics = try await query.result(for: healthStore)
        } catch let error as HKError where error.code == .errorNoData {
            return nil
        }
        let unit = HKUnit.count().unitDivided(by: .minute())
        guard let average = statistics?.averageQuantity(),
              let lowest = statistics?.minimumQuantity(),
              let highest = statistics?.maximumQuantity()
        else { return nil }
        return HealthNightHeartRate(
            average: average.doubleValue(for: unit),
            lowest: lowest.doubleValue(for: unit),
            highest: highest.doubleValue(for: unit)
        )
    }

    func earliestSampleStart(of type: HKSampleType) async throws -> Date? {
        try await HKSampleQueryDescriptor(
            predicates: [.sample(type: type)],
            sortDescriptors: [SortDescriptor(\.startDate, order: .forward)],
            limit: 1
        ).result(for: healthStore).first?.startDate
    }

    func readableHistoryStarts() async throws -> [Date] {
        guard #available(iOS 27.0, *) else { return [] }
        let limits = try await healthStore.earliestAuthorizedSampleDate(
            for: HealthAccessTypes.dailyRead
        )
        return Array(limits.values)
    }
}

/// Local days on the wire, as `yyyy-mm-dd`.
enum HealthDay {
    /// The calendar the days are counted in, whatever calendar the user's
    /// region shows.
    static var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = .current
        return calendar
    }

    /// The start of the day `text` names, or nil when it names none.
    static func start(of text: String, in calendar: Calendar = calendar) -> Date? {
        let parts = text.split(separator: "-", omittingEmptySubsequences: false).map { Int($0) }
        guard parts.count == 3, let year = parts[0], let month = parts[1], let day = parts[2],
              let noon = calendar.date(from: DateComponents(year: year, month: month, day: day, hour: 12))
        else { return nil }
        let start = calendar.startOfDay(for: noon)
        // A day such as 2026-02-31 rolls over into the next month.
        return string(from: start, in: calendar) == text ? start : nil
    }

    static func string(from date: Date, in calendar: Calendar = calendar) -> String {
        let day = calendar.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", day.year ?? 0, day.month ?? 0, day.day ?? 0)
    }
}
