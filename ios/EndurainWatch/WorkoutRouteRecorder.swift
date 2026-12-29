import CoreLocation
import Foundation
import HealthKit
import os

/// The GPS track and the heart-rate log of the workout being recorded on the
/// watch.
///
/// Filters Core Location fixes, stamps them with the latest heart rate, adds
/// them to the HealthKit workout route, and hands them in batches to the
/// [WatchRecordingWriter] for the durable store, so a crash costs at most
/// one batch. Every heart-rate reading taken while the workout runs is logged
/// the same way, whether or not a fix came with it, so a workout without GPS
/// keeps its heart rate.
@MainActor
final class WorkoutRouteRecorder {
    nonisolated private static let log = AppLogger.make(category: "WorkoutRouteRecorder")

    /// GPS fixes less accurate than this are not recorded.
    nonisolated static let maxHorizontalAccuracyMeters: CLLocationAccuracy = 50

    /// Whether [location] is accurate enough to record, show or time GPS by.
    /// A negative accuracy marks an invalid fix.
    nonisolated static func isUsable(_ location: CLLocation) -> Bool {
        return location.horizontalAccuracy >= 0
            && location.horizontalAccuracy <= maxHorizontalAccuracyMeters
    }

    /// A heart rate reading older than this is not attached to a point.
    static let heartRateFreshness: TimeInterval = 10

    /// Points, and heart-rate readings, are written to disk in batches of this
    /// size.
    static let pointFlushThreshold = 10

    private let healthStore: HKHealthStore
    private let writer: WatchRecordingWriter
    private var workoutBuilder: HKWorkoutBuilder?
    /// The newest insertion into the route; it waits for the earlier ones.
    private var routeInsertion: Task<Void, Never>?
    private var unsavedPoints: [WatchRecordedPoint] = []
    private var unsavedHeartRates: [WatchHeartRateReading] = []
    private var lastHeartRate: (bpm: Int, at: Date)?

    /// Every point of the workout so far, including those recorded before a
    /// relaunch.
    private(set) var points: [WatchRecordedPoint] = []

    /// Every heart-rate reading of the workout so far, including those
    /// recorded before a relaunch.
    private(set) var heartRates: [WatchHeartRateReading] = []

    init(healthStore: HKHealthStore, writer: WatchRecordingWriter) {
        self.healthStore = healthStore
        self.writer = writer
    }

    /// Starts the track of a new or recovered workout. Its fixes go to the
    /// route of [workoutBuilder], which HealthKit saves with the workout, also
    /// when the watch is locked and it cannot return the saved workout.
    ///
    /// The track recorded before a relaunch is inserted again, so the saved
    /// route is complete.
    func begin(
        with points: [WatchRecordedPoint],
        heartRates: [WatchHeartRateReading],
        workoutBuilder: HKWorkoutBuilder
    ) {
        self.points = points
        self.heartRates = heartRates
        self.workoutBuilder = workoutBuilder
        routeInsertion = nil
        unsavedPoints = []
        unsavedHeartRates = []
        lastHeartRate = heartRates.last.map { ($0.bpm, $0.timestamp) }
        insertIntoRoute(points.map(Self.location(from:)))
    }

    func reset() {
        workoutBuilder = nil
        routeInsertion = nil
        points = []
        heartRates = []
        unsavedPoints = []
        unsavedHeartRates = []
        lastHeartRate = nil
    }

    /// Remembers [bpm] for the next points when it is newer than the heart
    /// rate they get now, without logging it.
    func rememberHeartRate(_ bpm: Int, at date: Date) {
        guard bpm > 0, date > (lastHeartRate?.at ?? .distantPast) else { return }
        lastHeartRate = (bpm, date)
    }

    /// Remembers a heart-rate reading for the next points, and logs it when
    /// [recording] ran when it was taken. A reading that is not positive is
    /// ignored; one from before the start or from a pause is not logged, as
    /// on Wear OS, nor one not newer than the last logged (a sample a
    /// recovered query delivers again).
    func noteHeartRate(_ bpm: Int, at date: Date, for recording: WatchRecording) {
        guard bpm > 0 else { return }
        rememberHeartRate(bpm, at: date)
        guard recording.isRunning(at: date),
              date > (heartRates.last?.timestamp ?? .distantPast)
        else {
            return
        }
        let reading = WatchHeartRateReading(timestamp: date, bpm: bpm)
        heartRates.append(reading)
        unsavedHeartRates.append(reading)
        if unsavedHeartRates.count >= Self.pointFlushThreshold {
            flush()
        }
    }

    /// Adds the usable fixes taken while [recording] ran to the track. A fix
    /// counts by when it was taken, not when it arrived, as on Wear OS: one
    /// from before a pause can arrive during or after it, and belongs to the
    /// segment before it. Returns the points added.
    func record(_ locations: [CLLocation], for recording: WatchRecording) -> [WatchRecordedPoint] {
        let accepted = locations.compactMap { location in
            Self.isUsable(location)
                ? recording.segmentIndex(at: location.timestamp).map { (location: location, segmentIndex: $0) }
                : nil
        }
        guard !accepted.isEmpty else { return [] }
        let newPoints = accepted.map { fix in
            Self.point(
                from: fix.location,
                segmentIndex: fix.segmentIndex,
                heartRateBpm: freshHeartRate(at: fix.location.timestamp)
            )
        }
        points.append(contentsOf: newPoints)
        unsavedPoints.append(contentsOf: newPoints)
        insertIntoRoute(accepted.map(\.location))
        if unsavedPoints.count >= Self.pointFlushThreshold {
            flush()
        }
        return newPoints
    }

    /// Hands the points and readings not yet saved to the writer, which keeps
    /// any whose write fails for the next batch.
    func flush() {
        if !unsavedPoints.isEmpty {
            writer.postPoints(unsavedPoints)
            unsavedPoints = []
        }
        if !unsavedHeartRates.isEmpty {
            writer.postHeartRates(unsavedHeartRates)
            unsavedHeartRates = []
        }
    }

    /// Returns once HealthKit has every fix, which must be before the workout
    /// is finished.
    func waitForRoute() async {
        await routeInsertion?.value
    }

    // MARK: - Private

    private func freshHeartRate(at date: Date) -> Int? {
        guard let lastHeartRate,
              abs(date.timeIntervalSince(lastHeartRate.at)) <= Self.heartRateFreshness
        else {
            return nil
        }
        return lastHeartRate.bpm
    }

    private func insertIntoRoute(_ locations: [CLLocation]) {
        guard !locations.isEmpty,
              let routeBuilder = workoutBuilder?.routeBuilder(in: healthStore)
        else {
            return
        }
        let previous = routeInsertion
        routeInsertion = Task {
            await previous?.value
            do {
                try await routeBuilder.insertRouteData(locations)
            } catch {
                Self.log.error("Could not add to the workout route: \(error.localizedDescription, privacy: .private)")
            }
        }
    }

    // MARK: - Conversion

    nonisolated static func point(
        from location: CLLocation,
        segmentIndex: Int,
        heartRateBpm: Int?
    ) -> WatchRecordedPoint {
        let hasAltitude = location.verticalAccuracy >= 0
        return WatchRecordedPoint(
            timestamp: location.timestamp,
            latitude: location.coordinate.latitude,
            longitude: location.coordinate.longitude,
            segmentIndex: segmentIndex,
            elevationMeters: hasAltitude ? location.altitude : nil,
            horizontalAccuracyMeters: location.horizontalAccuracy,
            verticalAccuracyMeters: hasAltitude ? location.verticalAccuracy : nil,
            headingDegrees: location.course >= 0 ? location.course : nil,
            speedMetersPerSecond: location.speed >= 0 ? location.speed : nil,
            speedAccuracyMetersPerSecond: location.speedAccuracy >= 0 ? location.speedAccuracy : nil,
            heartRateBpm: heartRateBpm
        )
    }

    nonisolated static func location(from point: WatchRecordedPoint) -> CLLocation {
        return CLLocation(
            coordinate: CLLocationCoordinate2D(
                latitude: point.latitude,
                longitude: point.longitude
            ),
            altitude: point.elevationMeters ?? 0,
            horizontalAccuracy: point.horizontalAccuracyMeters ?? 10,
            verticalAccuracy: point.elevationMeters == nil ? -1 : (point.verticalAccuracyMeters ?? 10),
            course: point.headingDegrees ?? -1,
            speed: point.speedMetersPerSecond ?? -1,
            timestamp: point.timestamp
        )
    }
}
