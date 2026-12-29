import Foundation
import CoreLocation

/// Location authorization checks of `CoreLocationActivityRecorder`, and the
/// failed state a recording is left in when it loses them.
extension CoreLocationActivityRecorder {
    /// Whether location use allows collecting a route. Otherwise emits the
    /// typed failure, and asks for When In Use or precise location where the
    /// user has not answered yet, so they can retry once the prompt is
    /// answered.
    func mayCollect() -> Bool {
        switch manager.authorizationStatus {
        case .denied, .restricted:
            pipeline.events.emitFailed(
                ActivityRecorderCoordinator.reasonPermissionLost
            )
            return false
        case .notDetermined:
            // When In Use is enough: the background activity session keeps
            // updates coming with the screen locked.
            manager.requestWhenInUseAuthorization()
            pipeline.events.emitFailed(
                ActivityRecorderCoordinator.reasonPermissionLost
            )
            return false
        default:
            break
        }
        if manager.accuracyAuthorization == .reducedAccuracy {
            // Approximate fixes all fail `LocationFixPolicy`'s accuracy gate,
            // so the recording would have no route.
            requestFullAccuracyIfNeeded()
            pipeline.events.emitFailed(
                ActivityRecorderCoordinator.reasonPrecisionRequired
            )
            return false
        }
        return true
    }

    /// When the user turned Precise Location off, asks once per launch to
    /// turn it on for now; recording refuses to start until it is on.
    private func requestFullAccuracyIfNeeded() {
        guard !didRequestFullAccuracy else { return }
        didRequestFullAccuracy = manager.requestPreciseLocationIfNeeded(
            purposeKey: Self.fullAccuracyPurposeKey
        )
    }

    /// Stops the recording when location access is revoked or Precise
    /// Location is turned off, like Android ends collection when fine
    /// location is lost: every approximate fix fails `LocationFixPolicy`'s
    /// accuracy gate, so the recording would keep running without a route.
    /// Any other grant keeps it running: the background activity session
    /// keeps updates coming in the background under When In Use, and under
    /// Always for a user who granted it in Settings.
    func applyAuthorizationChange() async {
        guard isCollecting else {
            return
        }
        let reason: String
        switch manager.authorizationStatus {
        case .denied, .restricted:
            reason = ActivityRecorderCoordinator.reasonPermissionLost
        default:
            guard manager.accuracyAuthorization == .reducedAccuracy else {
                return
            }
            reason = ActivityRecorderCoordinator.reasonPrecisionRequired
        }
        await stopAndFail(reason)
    }

    /// Stops collecting, keeps the session failed, and reports [reason] to
    /// Flutter and the interruption to `onInterrupted`.
    func stopAndFail(_ reason: String) async {
        await stopCollection()
        await persistFailure()
        pipeline.events.emitFailed(reason)
        onInterrupted?()
    }

    /// Persists `statusFailed` so recovery requires explicit user action even
    /// if the failure event was dropped while Flutter was suspended.
    func persistFailure() async {
        guard let session = await store.loadSession(), session.isActive else {
            return
        }
        let nowMillis = LocationFixPolicy.nowMillis()
        await pipeline.saveSession(session.copyWith(
            status: ActiveActivitySessionData.statusFailed,
            pausedAt: .some(SessionTiming.pauseStart(session, nowMillis: nowMillis)),
            elapsedDurationSeconds: SessionTiming.elapsedSeconds(session, referenceMillis: nowMillis)
        ))
    }
}
