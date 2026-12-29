import Foundation

/// Configuration for `MovementAutoPauseDetector`: the per-recording settings
/// and the fixed movement thresholds.
///
/// Mirrors the Dart `MovementAutoPauseConfig`
/// (test/helpers/movement_auto_pause_detector.dart) and the
/// Android `MovementAutoPauseConfig`; keep all three implementations in sync.
/// Dart owns the canonical algorithm doc.
struct MovementAutoPauseConfig {
    var enabled: Bool = false
    var pauseDelayMillis: Int64 = 5_000
    /// Speed at or above which a sample counts as moving (about 2.2 km/h).
    let movingSpeedThresholdMetersPerSecond = 0.6
    /// Horizontal accuracy (meters) worse than this says nothing about
    /// movement, so coarse fixes cannot drive a pause or resume.
    let maxAccuracyMeters = 30.0
    /// Moving samples, with no still one between them, needed to auto-resume.
    let consecutiveMovingSamplesToResume = 3
}

/// The result of feeding a sample into `MovementAutoPauseDetector`.
enum MovementAutoPauseTransition {
    /// No pause/resume boundary was crossed.
    case none

    /// Stillness has persisted long enough; the caller should auto-pause.
    case autoPause

    /// Enough consecutive movement was observed while auto-paused; the caller
    /// should auto-resume (starting a new track segment).
    case autoResume
}

/// A single location sample as seen by the detector.
///
/// Deliberately independent of `CLLocation` so this type (and
/// `MovementAutoPauseDetector`) stay plain, easily unit-testable Swift; a fix
/// becomes a sample through `MovementSample(_:millis:)`.
struct MovementSample {
    let timestampMillis: Int64
    let latitude: Double
    let longitude: Double
    let speedMetersPerSecond: Double?
    let horizontalAccuracyMeters: Double?
}

/// Detects when an active recording should auto-pause due to inactivity, and
/// when it should auto-resume once movement is observed again.
///
/// Compiled into the iPhone and Apple Watch apps: the iPhone recorder and the
/// watch workout run the same detector.
///
/// Mirrors `MovementAutoPauseDetector` in
/// test/helpers/movement_auto_pause_detector.dart (the Dart
/// geolocator fallback recorder implements the same algorithm) and the
/// Android `MovementAutoPauseDetector.kt`; keep all three in sync.
///
/// Each fix is one of three things:
///  - moving: its reported speed reaches the threshold or, without a reported
///    speed, it is further from an earlier accurate fix (the anchor) than both
///    fixes' accuracy explains;
///  - still: its reported speed is below the threshold or, without a reported
///    speed, somebody walking would have left the anchor's accuracy radius by
///    now and this fix has not;
///  - unknown: its accuracy is poor, or it has no speed and it is too early
///    for its distance from the anchor to tell.
///
/// Only time known to be still counts towards the pause delay, so poor GPS
/// alone never pauses a recording: unknown time moves the start of the
/// stillness forward. It is given back when a later fix shows that the user
/// stayed near the anchor all along. A gap between accurate fixes is not
/// stillness either when the user moved away during it.
final class MovementAutoPauseDetector {
    private enum Evidence {
        case moving, still, unknown
    }

    private let config: MovementAutoPauseConfig

    /// The accurate fix later ones are compared with.
    private var anchor: MovementSample?
    /// When the current stillness started: the last movement, moved forward
    /// by the time nothing is known about. Callers back-date an auto-pause to
    /// it so the stillness delay is not counted as recorded time.
    private(set) var stillSinceMillis: Int64?
    /// Whether the newest fix fed to `onActivePoint` showed no movement.
    private(set) var isStill = false
    /// The time stillness was last timed to.
    private var timedToMillis: Int64?
    /// How far unknown fixes moved `stillSinceMillis` since `anchor`.
    private var unknownMillisSinceAnchor: Int64 = 0
    private var consecutiveMovingSamples = 0

    init(config: MovementAutoPauseConfig) {
        self.config = config
    }

    /// Resets all tracked history. Call this whenever the recording (re)starts
    /// or transitions between manual and auto pause/resume, so stale movement
    /// history from before the reset can never trigger a spurious transition
    /// afterward.
    func reset(movementAtMillis: Int64? = nil) {
        anchor = nil
        stillSinceMillis = movementAtMillis
        isStill = false
        timedToMillis = movementAtMillis
        unknownMillisSinceAnchor = 0
        consecutiveMovingSamples = 0
    }

    /// Feeds `sample` while the recording is actively collecting (not paused).
    /// Returns `.autoPause` on a still fix once stillness has persisted for at
    /// least `config.pauseDelayMillis`. No-ops (always returns `.none`) when
    /// auto-pause is disabled.
    func onActivePoint(_ sample: MovementSample) -> MovementAutoPauseTransition {
        guard config.enabled else {
            return .none
        }
        let nowMillis = sample.timestampMillis
        let evidence = self.evidence(of: sample)
        isStill = evidence == .still
        switch evidence {
        case .moving:
            stillSinceMillis = nowMillis
            timedToMillis = nowMillis
            return .none
        case .unknown:
            let unknownMillis = max(0, nowMillis - (timedToMillis ?? nowMillis))
            stillSinceMillis = (stillSinceMillis ?? nowMillis) + unknownMillis
            unknownMillisSinceAnchor += unknownMillis
            timedToMillis = nowMillis
            return .none
        case .still:
            return stillness(atMillis: nowMillis)
        }
    }

    /// Advances stillness timing to `millis` without a fix, while the
    /// recording is actively collecting. Core Location stops delivering fixes
    /// while the device is stationary, so `onActivePoint` alone would never
    /// see the stillness last long enough to auto-pause. Returns `.autoPause`
    /// under the same rule as a still fix at that time.
    func onStationary(atMillis millis: Int64) -> MovementAutoPauseTransition {
        guard config.enabled else {
            return .none
        }
        return stillness(atMillis: millis)
    }

    /// When the stillness that started at `stillSinceMillis` reaches the
    /// pause delay, or nil when auto-pause is disabled.
    var autoPauseDueAtMillis: Int64? {
        guard config.enabled, let since = stillSinceMillis else {
            return nil
        }
        return since + config.pauseDelayMillis
    }

    private func stillness(atMillis millis: Int64) -> MovementAutoPauseTransition {
        let since = stillSinceMillis ?? millis
        stillSinceMillis = since
        timedToMillis = millis
        return millis - since >= config.pauseDelayMillis ? .autoPause : .none
    }

    /// Feeds `sample` while the recording is auto-paused (monitoring continues
    /// so movement can be detected without user interaction). Returns
    /// `.autoResume` once `config.consecutiveMovingSamplesToResume` fixes
    /// showed movement with no still one between them.
    func onAutoPausedPoint(_ sample: MovementSample) -> MovementAutoPauseTransition {
        switch evidence(of: sample) {
        case .moving: consecutiveMovingSamples += 1
        case .unknown: break
        case .still: consecutiveMovingSamples = 0
        }
        guard consecutiveMovingSamples >= config.consecutiveMovingSamplesToResume else {
            return .none
        }
        consecutiveMovingSamples = 0
        stillSinceMillis = sample.timestampMillis
        timedToMillis = sample.timestampMillis
        isStill = false
        return .autoResume
    }

    /// What `sample` says about movement; a fix that settles it becomes the
    /// anchor for the next ones.
    private func evidence(of sample: MovementSample) -> Evidence {
        let accuracy = sample.horizontalAccuracyMeters ?? 0
        guard accuracy <= config.maxAccuracyMeters else {
            return .unknown
        }
        let threshold = config.movingSpeedThresholdMetersPerSecond
        let speed = sample.speedMetersPerSecond
        guard let from = anchor else {
            moveAnchor(to: sample)
            guard let speed else { return .unknown }
            return speed >= threshold ? .moving : .still
        }
        let sinceAnchorMillis = sample.timestampMillis - from.timestampMillis
        let meters = Self.haversineMeters(
            from.latitude,
            from.longitude,
            sample.latitude,
            sample.longitude
        )
        // Displacement inside the combined uncertainty radius is jitter, not
        // movement.
        let uncertainty = (from.horizontalAccuracyMeters ?? 0) + accuracy
        let walkedMeters = threshold * Double(sinceAnchorMillis) / 1000
        let movedAway = sinceAnchorMillis > 0 && meters > uncertainty && meters >= walkedMeters
        let stayed = !movedAway && walkedMeters > uncertainty

        let moving: Bool
        if let speed {
            moving = speed >= threshold
                || (movedAway && sinceAnchorMillis >= config.pauseDelayMillis)
        } else if movedAway || stayed {
            moving = movedAway
        } else {
            return .unknown
        }
        if stayed && !moving {
            stillSinceMillis = stillSinceMillis.map { $0 - unknownMillisSinceAnchor }
        }
        moveAnchor(to: sample)
        return moving ? .moving : .still
    }

    private func moveAnchor(to sample: MovementSample) {
        anchor = sample
        unknownMillisSinceAnchor = 0
    }

    private static let earthRadiusMeters = 6_371_000.0

    /// Great-circle distance in meters between two coordinates.
    ///
    /// The same haversine as the Android `GeoDistance`, pinned with it by
    /// test/fixtures/geo_distance_vectors.json; dependency-free (no
    /// `CLLocation.distance(from:)`) so this class stays a plain Swift type.
    static func haversineMeters(_ lat1: Double, _ lon1: Double, _ lat2: Double, _ lon2: Double) -> Double {
        let dLat = (lat2 - lat1) * .pi / 180
        let dLon = (lon2 - lon1) * .pi / 180
        let sinHalfLat = sin(dLat / 2)
        let sinHalfLon = sin(dLon / 2)
        let a = sinHalfLat * sinHalfLat
            + cos(lat1 * .pi / 180) * cos(lat2 * .pi / 180) * sinHalfLon * sinHalfLon
        let c = 2 * atan2(sqrt(a), sqrt(1 - a))
        return earthRadiusMeters * c
    }
}
