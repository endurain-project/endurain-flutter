import CoreLocation
import Foundation
import os

/// What location access lets a workout do. Only `allowed` starts one: like
/// the phone recorders and the Wear OS app, the watch records only with
/// precise location, as approximate fixes all fail
/// `WorkoutRouteRecorder.isUsable`.
enum WorkoutLocationAccess: Equatable {
    case allowed
    /// Not answered yet: starting asks.
    case notAsked
    /// Denied or restricted: only the Settings app can change it.
    case denied
    /// Granted with Precise Location off.
    case approximate

    init(status: CLAuthorizationStatus, accuracy: CLAccuracyAuthorization) {
        switch status {
        case .notDetermined:
            self = .notAsked
        case .denied, .restricted:
            self = .denied
        default:
            self = accuracy == .reducedAccuracy ? .approximate : .allowed
        }
    }
}

/// The Core Location stream of a watch workout.
///
/// Runs best-accuracy fitness updates, background included, from the start
/// countdown (to warm up GPS) to the end of the workout, and reports fixes
/// and authorization changes to its owner on the main actor.
@MainActor
final class WorkoutLocationSource: NSObject {
    nonisolated private static let log = AppLogger.make(category: "WorkoutLocationSource")

    private let manager: CLLocationManager
    private var isUpdating = false
    private var didRequestFullAccuracy = false

    /// Key of the purpose string under
    /// `NSLocationTemporaryUsageDescriptionDictionary` in Info.plist.
    static let fullAccuracyPurposeKey = "EndurainWorkoutRoute"

    /// Called with every batch of fixes Core Location delivers.
    var onLocations: (([CLLocation]) -> Void)?

    /// Called when the location authorization or its accuracy changes.
    var onAccessChange: ((WorkoutLocationAccess) -> Void)?

    init(manager: CLLocationManager = CLLocationManager()) {
        self.manager = manager
        super.init()
        manager.delegate = self
    }

    var access: WorkoutLocationAccess {
        return WorkoutLocationAccess(
            status: manager.authorizationStatus,
            accuracy: manager.accuracyAuthorization
        )
    }

    /// Asks for When In Use access if the user has not answered yet.
    func requestAuthorizationIfNeeded() {
        if manager.authorizationStatus == .notDetermined {
            manager.requestWhenInUseAuthorization()
        } else {
            requestFullAccuracyIfNeeded()
        }
    }

    /// When the user granted access but turned Precise Location off, asks
    /// once per launch to turn it on for now; a workout does not start
    /// until it is on.
    func requestFullAccuracyIfNeeded() {
        guard !didRequestFullAccuracy else { return }
        didRequestFullAccuracy = manager.requestPreciseLocationIfNeeded(
            purposeKey: Self.fullAccuracyPurposeKey
        )
    }

    func start() {
        guard !isUpdating else { return }
        isUpdating = true
        manager.applyFitnessConfiguration(distanceFilter: kCLDistanceFilterNone)
        manager.allowsBackgroundLocationUpdates = true
        manager.startUpdatingLocation()
    }

    func stop() {
        guard isUpdating else { return }
        isUpdating = false
        manager.stopUpdatingLocation()
        manager.allowsBackgroundLocationUpdates = false
    }
}

// MARK: - CLLocationManagerDelegate

extension WorkoutLocationSource: CLLocationManagerDelegate {
    nonisolated func locationManager(
        _ manager: CLLocationManager,
        didUpdateLocations locations: [CLLocation]
    ) {
        Task { @MainActor in
            self.onLocations?(locations)
        }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        Self.log.error("Location update failed: \(error.localizedDescription, privacy: .private)")
    }

    nonisolated func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        let access = WorkoutLocationAccess(
            status: manager.authorizationStatus,
            accuracy: manager.accuracyAuthorization
        )
        Task { @MainActor in
            self.onAccessChange?(access)
            self.requestFullAccuracyIfNeeded()
        }
    }
}
