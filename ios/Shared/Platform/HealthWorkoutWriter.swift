import CoreLocation
import Foundation
import HealthKit

/// A workout Endurain saves to Health after it was recorded, with what it
/// holds besides the workout itself.
struct HealthWorkoutContent {
    /// Names the workout, so saving the same recording again replaces it.
    let syncIdentifier: String
    let configuration: HKWorkoutConfiguration
    let start: Date
    let end: Date
    let events: [HKWorkoutEvent]
    /// Distance and heart rate. Those of a type the user does not let
    /// Endurain save are left out.
    let samples: [HKQuantitySample]
    let route: [CLLocation]
}

/// Saves a finished recording to Health as one workout: the iPhone's own
/// recordings, and the watch's when the session that recorded it is gone.
enum HealthWorkoutWriter {
    /// Names a saved workout by [syncIdentifier], so saving the same workout
    /// again replaces it instead of adding a second one.
    static func metadata(syncIdentifier: String) -> [String: Any] {
        return [
            HKMetadataKeySyncIdentifier: syncIdentifier,
            HKMetadataKeySyncVersion: 1,
        ]
    }

    static func save(_ content: HealthWorkoutContent, to healthStore: HKHealthStore) async throws {
        let builder = HKWorkoutBuilder(
            healthStore: healthStore,
            configuration: content.configuration,
            device: .local()
        )
        try await builder.beginCollection(at: content.start)
        try await builder.addMetadata(metadata(syncIdentifier: content.syncIdentifier))
        if !content.events.isEmpty {
            try await builder.addWorkoutEvents(content.events)
        }
        let samples = allowed(content.samples, in: healthStore)
        if !samples.isEmpty {
            try await builder.addSamples(samples)
        }
        if !content.route.isEmpty, let route = builder.routeBuilder(in: healthStore) {
            try await route.insertRouteData(content.route)
        }
        try await builder.endCollection(at: content.end)
        _ = try await builder.finishWorkout()
    }

    /// The [samples] of the types the user lets Endurain save.
    static func allowed(_ samples: [HKQuantitySample], in healthStore: HKHealthStore) -> [HKQuantitySample] {
        return samples.filter {
            healthStore.authorizationStatus(for: $0.quantityType) == .sharingAuthorized
        }
    }

    /// The pause and resume events of [pauses].
    static func events(pauses: [DateInterval]) -> [HKWorkoutEvent] {
        return pauses.flatMap {
            [event(.pause, at: $0.start), event(.resume, at: $0.end)]
        }
    }

    static func event(_ type: HKWorkoutEventType, at date: Date) -> HKWorkoutEvent {
        return HKWorkoutEvent(type: type, dateInterval: DateInterval(start: date, duration: 0), metadata: nil)
    }

    /// The distance type of a workout of [activityType]: the one HealthKit
    /// defines for its sport, else walking and running distance. Sailing, surfing and
    /// snowshoeing have none, and rowing, paddling, cross-country skiing and
    /// skating have one only since iOS 18 and watchOS 11.
    static func distanceType(for activityType: HKWorkoutActivityType) -> HKQuantityType {
        return HKQuantityType(distanceIdentifier(for: activityType))
    }

    private static func distanceIdentifier(for activityType: HKWorkoutActivityType) -> HKQuantityTypeIdentifier {
        switch activityType {
        case .cycling:
            return .distanceCycling
        case .swimming:
            return .distanceSwimming
        case .downhillSkiing, .snowboarding:
            return .distanceDownhillSnowSports
        default:
            break
        }
        if #available(iOS 18.0, watchOS 11.0, *) {
            switch activityType {
            case .rowing:
                return .distanceRowing
            case .paddleSports:
                return .distancePaddleSports
            case .crossCountrySkiing:
                return .distanceCrossCountrySkiing
            case .skatingSports:
                return .distanceSkatingSports
            default:
                break
            }
        }
        return .distanceWalkingRunning
    }
}

extension HKWorkoutBuilder {
    /// The builder of this workout's route, or nil when the user does not let
    /// Endurain save routes.
    func routeBuilder(in healthStore: HKHealthStore) -> HKWorkoutRouteBuilder? {
        let type = HKSeriesType.workoutRoute()
        guard healthStore.authorizationStatus(for: type) == .sharingAuthorized else { return nil }
        return seriesBuilder(for: type) as? HKWorkoutRouteBuilder
    }
}
