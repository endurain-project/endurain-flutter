import Foundation

/// Advances durable distance and elapsed-time announcement state.
///
/// Mirrors the Android `AnnouncementScheduler` object exactly — see its doc
/// comment for the full rationale. Delegates crossing detection to
/// `AnnouncementThresholdCalculator` and rendering to
/// `AnnouncementSpeechBuilder`. `onFix` accumulates the geodesic distance of
/// the fixes `AnnouncementDistanceFilter` keeps;
/// `onElapsedTime` advances time milestones independently while stationary.
enum AnnouncementScheduler {
    struct Result {
        let state: AnnouncementStateData
        let announcements: [String]
    }

    /// Advances a time-based schedule without requiring a location fix.
    /// Paused time is excluded by the caller through `SessionTiming`; distance
    /// remains at the latest value accumulated by `onFix`.
    static func onElapsedTime(
        state: AnnouncementStateData,
        elapsedSeconds: Int
    ) -> Result {
        guard state.enabled, state.isTimeBased else {
            return Result(state: state, announcements: [])
        }
        let monotonicElapsedSeconds = max(state.lastElapsedSeconds, elapsedSeconds)
        let crossing = AnnouncementThresholdCalculator.latestCrossing(
            intervalValue: Double(state.timeIntervalSeconds),
            // The durable index is authoritative. Elapsed state may already
            // have advanced past an unannounced threshold on a resumed GPS fix.
            previousCumulative: 0,
            newCumulative: Double(monotonicElapsedSeconds),
            lastAnnouncedIndex: state.lastAnnouncedTimeIndex
        )
        var updated = state.copyWith(lastElapsedSeconds: monotonicElapsedSeconds)
        guard let crossing else {
            return Result(state: updated, announcements: [])
        }

        let crossingElapsedSeconds = Int(crossing.thresholdValue.rounded())
        updated = updated.copyWith(
            lastAnnouncedTimeIndex: crossing.thresholdIndex,
            lastAnnouncementDistanceMeters: state.cumulativeDistanceMeters,
            lastAnnouncementElapsedSeconds: crossingElapsedSeconds
        )
        let announcement = AnnouncementSpeechBuilder.build(
            state: state,
            distanceMeters: state.cumulativeDistanceMeters,
            elapsedSeconds: crossingElapsedSeconds
        )
        return Result(state: updated, announcements: [announcement])
    }

    /// Passes an accepted fix through `AnnouncementDistanceFilter` and counts
    /// the fixes it keeps, which may be none (a dropped or held fix) or
    /// several (a held segment head the fix settles).
    ///
    /// - Parameters:
    ///   - timeMillis: the fix's own time, which the filter judges speed by.
    ///   - elapsedSeconds: the recording time at the fix.
    ///   - isNewSegment: true when this fix starts a new track segment (a
    ///     pause/resume boundary or a large time gap). The distance/time seed
    ///     is reset without computing a delta so a segment break can never be
    ///     mistaken for real distance covered.
    static func onFix(
        state: AnnouncementStateData,
        latitude: Double,
        longitude: Double,
        timeMillis: Int64,
        elapsedSeconds: Int,
        isNewSegment: Bool
    ) -> Result {
        guard state.enabled else {
            return Result(state: state, announcements: [])
        }
        let cap = state.maxSpeedMetersPerSecond
        var events: [AnnouncementFilterEvent] = []
        var filter = state.filter
        if isNewSegment {
            let started = AnnouncementDistanceFilter.startSegment(filter, maxSpeed: cap)
            filter = started.state
            events += started.events
        }
        let fix = AnnouncementFix(
            latitude: latitude,
            longitude: longitude,
            timeMillis: timeMillis,
            elapsedSeconds: elapsedSeconds
        )
        let added = AnnouncementDistanceFilter.addFix(filter, fix, maxSpeed: cap)
        events += added.events

        var current = state.copyWith(filter: added.state)
        var announcements: [String] = []
        for event in events {
            switch event {
            case .startSegment:
                current = current.copyWith(lastLatitude: .some(nil), lastLongitude: .some(nil))
            case .keep(let kept):
                let counted = countFix(current, kept)
                current = counted.state
                announcements += counted.announcements
            }
        }
        return Result(state: current, announcements: announcements)
    }

    /// Adds the distance to a kept fix and speaks a threshold it crosses.
    private static func countFix(_ state: AnnouncementStateData, _ fix: AnnouncementFix) -> Result {
        let latitude = fix.latitude
        let longitude = fix.longitude
        let elapsedSeconds = fix.elapsedSeconds
        guard
            let lastLatitude = state.lastLatitude,
            let lastLongitude = state.lastLongitude
        else {
            let seeded = state.copyWith(
                lastLatitude: .some(latitude),
                lastLongitude: .some(longitude),
                lastElapsedSeconds: elapsedSeconds
            )
            return Result(state: seeded, announcements: [])
        }

        let deltaMeters = GeodesicDistance.meters(
            lat1: lastLatitude,
            lon1: lastLongitude,
            lat2: latitude,
            lon2: longitude
        )
        let newCumulativeDistance = state.cumulativeDistanceMeters + deltaMeters
        let previousElapsed = state.lastElapsedSeconds
        let monotonicElapsedSeconds = max(previousElapsed, elapsedSeconds)

        let crossing: AnnouncementThresholdCalculator.Crossing?
        if state.isTimeBased {
            crossing = AnnouncementThresholdCalculator.latestCrossing(
                intervalValue: Double(state.timeIntervalSeconds),
                previousCumulative: Double(previousElapsed),
                newCumulative: Double(monotonicElapsedSeconds),
                lastAnnouncedIndex: state.lastAnnouncedTimeIndex
            )
        } else {
            crossing = AnnouncementThresholdCalculator.latestCrossing(
                intervalValue: state.distanceIntervalMeters,
                previousCumulative: state.cumulativeDistanceMeters,
                newCumulative: newCumulativeDistance,
                lastAnnouncedIndex: state.lastAnnouncedDistanceIndex
            )
        }

        var updated = state.copyWith(
            cumulativeDistanceMeters: newCumulativeDistance,
            lastLatitude: .some(latitude),
            lastLongitude: .some(longitude),
            lastElapsedSeconds: monotonicElapsedSeconds
        )
        guard let crossing else {
            return Result(state: updated, announcements: [])
        }

        let elapsedSpan = monotonicElapsedSeconds - previousElapsed
        let interpolatedDistanceMeters: Double
        let interpolatedElapsedSeconds: Int
        if state.isTimeBased {
            interpolatedElapsedSeconds = Int(crossing.thresholdValue.rounded())
            interpolatedDistanceMeters = state.cumulativeDistanceMeters
                + crossing.interpolationFraction * deltaMeters
            updated = updated.copyWith(
                lastAnnouncedTimeIndex: crossing.thresholdIndex,
                lastAnnouncementDistanceMeters: interpolatedDistanceMeters,
                lastAnnouncementElapsedSeconds: interpolatedElapsedSeconds
            )
        } else {
            interpolatedDistanceMeters = crossing.thresholdValue
            interpolatedElapsedSeconds = Int(
                (Double(previousElapsed) + crossing.interpolationFraction * Double(elapsedSpan))
                    .rounded()
            )
            updated = updated.copyWith(
                lastAnnouncedDistanceIndex: crossing.thresholdIndex,
                lastAnnouncementDistanceMeters: interpolatedDistanceMeters,
                lastAnnouncementElapsedSeconds: interpolatedElapsedSeconds
            )
        }
        let announcement = AnnouncementSpeechBuilder.build(
            state: state,
            distanceMeters: interpolatedDistanceMeters,
            elapsedSeconds: interpolatedElapsedSeconds
        )
        return Result(state: updated, announcements: [announcement])
    }
}
