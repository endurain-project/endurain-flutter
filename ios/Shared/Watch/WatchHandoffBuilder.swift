import Foundation

/// Builds the handoff envelope for a finished watch workout.
///
/// The result is exactly what the Dart `WatchSessionHandoff.fromJson` reads:
/// the session in the shape of `ActiveActivitySession`, the points in the
/// shape of `RecordedActivityPoint`, every heart-rate reading (also those
/// without a GPS fix), every pause, the Lap marks when there are any, the
/// total distance when there is one and the account the workout started with
/// when it had one.
enum WatchHandoffBuilder {
    static func envelope(
        recording: WatchRecording,
        points: [WatchRecordedPoint],
        heartRates: [WatchHeartRateReading],
        distanceMeters: Double?,
        endedAt: Date,
        elapsedSeconds: TimeInterval,
        healthWorkoutId: String?
    ) -> [String: Any] {
        let end = max(endedAt, recording.startedAt)
        var session: [String: Any] = [
            "schemaVersion": WatchProtocol.sessionSchemaVersion,
            "localSessionId": recording.sessionId,
            "activityType": recording.activityType.rawValue,
            "status": "completed",
            "startedAt": WatchProtocol.timestamp(recording.startedAt),
            "endedAt": WatchProtocol.timestamp(end),
            "elapsedDurationSeconds": max(0, Int(elapsedSeconds.rounded())),
            "currentSegmentIndex": recording.segmentIndex,
            "autoPauseEnabled": recording.autoPause.enabled,
            "autoPauseDelaySeconds": recording.autoPause.delaySeconds,
            "pausedAutomatically": false,
        ]
        if !recording.laps.isEmpty {
            session["laps"] = recording.laps.map { $0.toMap() }
        }
        if let account = recording.account {
            session["connectionOrigin"] = account.origin
            session["connectionProfileId"] = account.profileId
        }
        var envelope: [String: Any] = [
            "version": WatchProtocol.payloadVersion,
            "source": WatchProtocol.source,
            "session": session,
            "points": points
                .sorted { $0.timestamp < $1.timestamp }
                .map { $0.jsonObject() },
            "heartRate": heartRates
                .sorted { $0.timestamp < $1.timestamp }
                .map { $0.jsonObject() },
            "pauses": pauses(of: recording, endedAt: end).map { pause in
                [
                    "start": WatchProtocol.timestamp(pause.start),
                    "end": WatchProtocol.timestamp(pause.end),
                ]
            },
        ]
        if let distanceMeters, distanceMeters > 0 {
            envelope["distanceMeters"] = distanceMeters
        }
        if let healthWorkoutId, !healthWorkoutId.isEmpty {
            envelope["healthWorkoutId"] = healthWorkoutId
        }
        return envelope
    }

    static func data(
        recording: WatchRecording,
        points: [WatchRecordedPoint],
        heartRates: [WatchHeartRateReading],
        distanceMeters: Double?,
        endedAt: Date,
        elapsedSeconds: TimeInterval,
        healthWorkoutId: String?
    ) throws -> Data {
        return try JSONSerialization.data(withJSONObject: envelope(
            recording: recording,
            points: points,
            heartRates: heartRates,
            distanceMeters: distanceMeters,
            endedAt: endedAt,
            elapsedSeconds: elapsedSeconds,
            healthWorkoutId: healthWorkoutId
        ))
    }

    /// The pauses of [recording] by time; one still open when it ended at
    /// [endedAt] closes then.
    private static func pauses(of recording: WatchRecording, endedAt: Date) -> [DateInterval] {
        var pauses = recording.pauses
        if let pausedAt = recording.pausedAt {
            pauses.append(DateInterval(start: pausedAt, end: max(endedAt, pausedAt)))
        }
        return pauses.sorted { $0.start < $1.start }
    }

    /// When a recording that was cut short ended: its last point or heart-rate
    /// reading, or the start when it has neither, and never before a pause
    /// still open began (test/fixtures/watch_interrupted_end_vectors.json).
    static func endOfInterruptedRecording(
        _ recording: WatchRecording,
        points: [WatchRecordedPoint],
        heartRates: [WatchHeartRateReading]
    ) -> Date {
        let times = points.map { $0.timestamp } + heartRates.map { $0.timestamp }
            + [recording.pausedAt, recording.startedAt].compactMap { $0 }
        return times.max() ?? recording.startedAt
    }
}
