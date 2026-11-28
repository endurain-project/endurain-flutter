import Foundation

/// The phone's auto-pause setting (the Dart `AutoPauseSettingsRepository`),
/// as the watch records a workout with it.
struct WatchAutoPauseSettings: Codable, Equatable {
    var enabled: Bool
    var delaySeconds: Int

    /// Used until the phone has sent its setting, and for a recording saved
    /// before workouts kept one.
    static let disabled = WatchAutoPauseSettings(enabled: false, delaySeconds: 5)
}

/// Wire contract between the Endurain iPhone app and its Apple Watch app.
///
/// Compiled into both targets. The watch sends each finished session as a
/// JSON file (`WCSession.transferFile`) whose body is exactly the envelope the
/// Dart `WatchSessionHandoff.fromJson` reads. The phone keeps the file until
/// Dart has stored the activity, then sends an acknowledgement back
/// (`WCSession.transferUserInfo`) so the watch can drop its copy. The phone's
/// settings travel the other way as the application context
/// (`WCSession.updateApplicationContext`), where the latest value wins.
enum WatchProtocol {
    /// Mirrors `WatchSessionHandoff.currentPayloadVersion` in Dart. Bump both
    /// together when the envelope changes shape.
    static let payloadVersion = 1

    /// Mirrors the Dart `WatchSource.appleWatch` name.
    static let source = "appleWatch"

    /// Mirrors `ActiveActivitySession.currentSchemaVersion` in Dart.
    static let sessionSchemaVersion = 3

    // Metadata of a file transfer and keys of a user-info transfer.
    static let keyKind = "kind"
    static let keyVersion = "version"
    static let keySessionId = "sessionId"

    /// A file transfer carrying one finished session.
    static let kindHandoff = "handoff"

    /// A user-info transfer confirming the phone stored a session.
    static let kindAcknowledgement = "ack"

    // Keys of the settings application context. They are also the argument
    // names of the Dart `publishSettings` channel call, with `keyVersion`.
    static let keyAutoPauseEnabled = "autoPauseEnabled"
    static let keyAutoPauseDelaySeconds = "autoPauseDelaySeconds"

    static func handoffMetadata(sessionId: String) -> [String: Any] {
        return [
            keyKind: kindHandoff,
            keyVersion: payloadVersion,
            keySessionId: sessionId,
        ]
    }

    static func acknowledgement(sessionId: String) -> [String: Any] {
        return [
            keyKind: kindAcknowledgement,
            keyVersion: payloadVersion,
            keySessionId: sessionId,
        ]
    }

    static func settingsContext(_ settings: WatchAutoPauseSettings) -> [String: Any] {
        return [
            keyVersion: payloadVersion,
            keyAutoPauseEnabled: settings.enabled,
            keyAutoPauseDelaySeconds: settings.delaySeconds,
        ]
    }

    /// The auto-pause setting in a settings context or `publishSettings`
    /// arguments, or nil when one is missing, malformed (a delay below one
    /// second) or of a newer version.
    static func autoPauseSettings(in payload: [String: Any]) -> WatchAutoPauseSettings? {
        guard isSupported(version: payload[keyVersion]),
              let enabled = payload[keyAutoPauseEnabled] as? Bool,
              let delay = payload[keyAutoPauseDelaySeconds] as? NSNumber,
              delay.intValue >= 1
        else {
            return nil
        }
        return WatchAutoPauseSettings(enabled: enabled, delaySeconds: delay.intValue)
    }

    /// Whether a payload stamped with [version] can be read by this build.
    ///
    /// Older versions are accepted, and so is a missing one (written before
    /// payloads carried it). A newer version must not be processed or
    /// acknowledged: the sender keeps it, so an updated app can still read
    /// it. Android Wear and the phone apply the same rule.
    static func isSupported(version: Any?) -> Bool {
        guard let version else {
            return true
        }
        guard let number = version as? NSNumber else {
            return false
        }
        return number.intValue <= payloadVersion
    }

    /// The session id an acknowledgement confirms, or nil for any other
    /// payload.
    ///
    /// Any version is accepted: an acknowledgement only names a session the
    /// phone has stored, so rejecting a newer one would leave workouts stuck in
    /// the watch outbox whenever the phone app updates before the watch app.
    static func acknowledgedSessionId(in userInfo: [String: Any]) -> String? {
        guard userInfo[keyKind] as? String == kindAcknowledgement,
              let sessionId = userInfo[keySessionId] as? String,
              !sessionId.isEmpty
        else {
            return nil
        }
        return sessionId
    }

    /// UTC ISO-8601 with milliseconds, the format the Dart models write.
    static func timestamp(_ date: Date) -> String {
        return isoFormatter.string(from: date)
    }

    static func date(fromTimestamp value: String) -> Date? {
        return isoFormatter.date(from: value)
    }

    // Safe to share: it is configured once here and only read afterwards,
    // and Foundation's formatters are thread-safe for formatting and parsing.
    // `Date.ISO8601FormatStyle` (Sendable) rounds and parses differently,
    // which would change the wire format.
    nonisolated(unsafe) private static let isoFormatter: ISO8601DateFormatter = {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        formatter.timeZone = TimeZone(identifier: "UTC")
        return formatter
    }()
}
