import Foundation

/// Builds the handoff envelope for a finished watch workout.
///
/// The result is exactly what the Dart `WatchSessionHandoff.fromJson` reads:
/// the session in the shape of `ActiveActivitySession`, the points in the
/// shape of `RecordedActivityPoint`, every heart-rate reading (also those
/// without a GPS fix) and the total distance when there is one.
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
        let session: [String: Any] = [
            "schemaVersion": WatchProtocol.sessionSchemaVersion,
            "localSessionId": recording.sessionId,
            "activityType": recording.activityType.rawValue,
            "status": "completed",
            "startedAt": WatchProtocol.timestamp(recording.startedAt),
            "endedAt": WatchProtocol.timestamp(max(endedAt, recording.startedAt)),
            "elapsedDurationSeconds": max(0, Int(elapsedSeconds.rounded())),
            "currentSegmentIndex": recording.segmentIndex,
            "autoPauseEnabled": recording.autoPause.enabled,
            "autoPauseDelaySeconds": recording.autoPause.delaySeconds,
            "pausedAutomatically": false,
        ]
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

    /// When a recording that was cut short ended: its last point or heart-rate
    /// reading, or the start when it has neither.
    static func endOfInterruptedRecording(
        _ recording: WatchRecording,
        points: [WatchRecordedPoint],
        heartRates: [WatchHeartRateReading]
    ) -> Date {
        let last = (points.map { $0.timestamp } + heartRates.map { $0.timestamp }).max()
        return max(last ?? recording.startedAt, recording.startedAt)
    }
}
