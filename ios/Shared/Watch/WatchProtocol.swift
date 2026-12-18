import Foundation

/// The phone's auto-pause setting (the Dart `AutoPauseSettingsRepository`),
/// as the watch records a workout with it.
struct WatchAutoPauseSettings: Codable, Equatable {
    var enabled: Bool
    var delaySeconds: Int

    /// Used until the phone has sent its setting, and for a recording saved
    /// before workouts kept one.
    static let disabled = WatchAutoPauseSettings(enabled: false, delaySeconds: defaultDelaySeconds)

    /// The Dart `AutoPauseSettingsRepository.defaultDelaySeconds`.
    static let defaultDelaySeconds = 5
}

/// The phone's settings the watch follows (the Dart `WatchSettings`).
struct WatchSettings: Equatable {
    var autoPause: WatchAutoPauseSettings

    /// The units the phone app shows, `metric` or `imperial`; nil when not
    /// known, as from a phone app released before it shared them.
    var measurementSystem: String?

    /// `WatchProtocol.keySplitIntervals` as the phone sent it; nil when it
    /// sent none.
    var splitIntervals: String? = nil

    /// `WatchProtocol.keyFavoriteActivityTypes` as the phone sent it; nil
    /// when it sent none.
    var favoriteActivityTypes: String? = nil

    /// The account signed in on the phone; nil while none is.
    var account: WatchAccount? = nil
}

/// The account signed in on the phone (the Dart `ConnectionProfile`), sent
/// with the settings. A watch workout belongs to the one signed in when it
/// started, so the phone uploads it there even after a switch.
struct WatchAccount: Codable, Equatable {
    /// The server origin (`connectionOrigin`).
    var origin: String
    /// The profile id (`connectionProfileId`).
    var profileId: String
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
    static let payloadVersion = 3

    /// The version of the settings application context, apart from
    /// [payloadVersion] so a handoff change leaves an older watch app reading
    /// the phone's settings. Bump it only when the context changes in a way
    /// an older watch cannot read; `SETTINGS_VERSION` in `WatchProtocol.kt`
    /// mirrors it.
    static let settingsVersion = 2

    /// Mirrors the Dart `WatchSource.appleWatch` name.
    static let source = "appleWatch"

    /// Mirrors `ActiveActivitySession.currentSchemaVersion` in Dart.
    static let sessionSchemaVersion = 4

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
    /// Optional: a watch app that does not know it reads the rest.
    static let keyMeasurementSystem = "measurementSystem"
    static let measurementSystemMetric = "metric"
    static let measurementSystemImperial = "imperial"
    /// Optional: the phone's split of each activity type, a JSON object from
    /// activity type API value to the Dart `SplitInterval.toJson`, as a string
    /// the phone passes on unread.
    static let keySplitIntervals = "splitIntervals"
    /// Optional: the four activity types the phone's picker lists first, a
    /// JSON array of activity type API values (the Dart
    /// `FavoriteActivityTypes.toJsonString`), as a string the phone passes on
    /// unread.
    static let keyFavoriteActivityTypes = "favoriteActivityTypes"
    /// Optional: the origin and profile id of the account signed in on the
    /// phone, both left out while none is. A watch app that does not know
    /// them reads the rest.
    static let keyConnectionOrigin = "connectionOrigin"
    static let keyConnectionProfileId = "connectionProfileId"

    /// The shortest auto-pause delay a settings payload may carry
    /// (`MIN_AUTO_PAUSE_DELAY_SECONDS` in `WatchProtocol.kt`).
    static let minAutoPauseDelaySeconds = 1

    /// The largest session file the phone reads into memory
    /// (`MAX_PAYLOAD_BYTES` in `WatchProtocol.kt`). A workout point is about
    /// 220 bytes of JSON at one fix per second, so this holds about 40 hours;
    /// anything bigger is not a session the watch app writes.
    static let maxPayloadBytes = 32 * 1024 * 1024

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

    static func settingsContext(_ settings: WatchSettings) -> [String: Any] {
        var context: [String: Any] = [
            keyVersion: settingsVersion,
            keyAutoPauseEnabled: settings.autoPause.enabled,
            keyAutoPauseDelaySeconds: settings.autoPause.delaySeconds,
        ]
        context[keyMeasurementSystem] = settings.measurementSystem
        context[keySplitIntervals] = settings.splitIntervals
        context[keyFavoriteActivityTypes] = settings.favoriteActivityTypes
        context[keyConnectionOrigin] = settings.account?.origin
        context[keyConnectionProfileId] = settings.account?.profileId
        return context
    }

    /// The settings in a settings context, or nil when it is of a newer
    /// [settingsVersion] or its auto-pause setting is missing or malformed.
    static func settings(in context: [String: Any]) -> WatchSettings? {
        guard isSupported(version: context[keyVersion], current: settingsVersion) else {
            return nil
        }
        return settings(fields: context)
    }

    /// The settings in the fields of a settings context or of the Dart
    /// `publishSettings` arguments, whose `version` is the channel's and is
    /// checked by the channel; nil when the auto-pause setting is missing or
    /// malformed. Units this build does not know are left out, and so is an
    /// account without both a non-empty origin and profile id.
    static func settings(fields payload: [String: Any]) -> WatchSettings? {
        guard let autoPause = autoPauseSettings(fields: payload) else {
            return nil
        }
        let units = payload[keyMeasurementSystem] as? String
        return WatchSettings(
            autoPause: autoPause,
            measurementSystem: [measurementSystemMetric, measurementSystemImperial].contains(units) ? units : nil,
            splitIntervals: payload[keySplitIntervals] as? String,
            favoriteActivityTypes: payload[keyFavoriteActivityTypes] as? String,
            account: account(in: payload)
        )
    }

    private static func account(in payload: [String: Any]) -> WatchAccount? {
        guard let origin = payload[keyConnectionOrigin] as? String, !origin.isEmpty,
              let profileId = payload[keyConnectionProfileId] as? String, !profileId.isEmpty
        else {
            return nil
        }
        return WatchAccount(origin: origin, profileId: profileId)
    }

    /// The auto-pause setting in a settings context, or nil when the context
    /// is of a newer [settingsVersion] or the setting is missing or malformed.
    static func autoPauseSettings(in context: [String: Any]) -> WatchAutoPauseSettings? {
        guard isSupported(version: context[keyVersion], current: settingsVersion) else {
            return nil
        }
        return autoPauseSettings(fields: context)
    }

    /// The auto-pause setting in [payload], or nil when it is missing or
    /// malformed (a delay below [minAutoPauseDelaySeconds]).
    private static func autoPauseSettings(fields payload: [String: Any]) -> WatchAutoPauseSettings? {
        guard let enabled = payload[keyAutoPauseEnabled] as? Bool,
              let delay = payload[keyAutoPauseDelaySeconds] as? NSNumber,
              delay.intValue >= minAutoPauseDelaySeconds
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
    /// it. Kotlin and Dart apply the same rule.
    static func isSupported(version: Any?) -> Bool {
        return isSupported(version: version, current: payloadVersion)
    }

    /// [isSupported(version:)] against [current], the version this build
    /// writes.
    private static func isSupported(version: Any?, current: Int) -> Bool {
        guard let version else {
            return true
        }
        guard let number = version as? NSNumber else {
            return false
        }
        return number.intValue <= current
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

    /// Reads an ISO-8601 timestamp with or without fractional seconds, as
    /// Kotlin's `Instant.parse` and Dart's `DateTime.parse` do.
    static func date(fromTimestamp value: String) -> Date? {
        return isoFormatter.date(from: value) ?? wholeSecondsFormatter.date(from: value)
    }

    // Safe to share: they are configured once here and only read afterwards,
    // and Foundation's formatters are thread-safe for formatting and parsing.
    // `Date.ISO8601FormatStyle` (Sendable) rounds and parses differently,
    // which would change the wire format.
    nonisolated(unsafe) private static let isoFormatter = makeFormatter([.withInternetDateTime, .withFractionalSeconds])
    nonisolated(unsafe) private static let wholeSecondsFormatter = makeFormatter([.withInternetDateTime])

    private static func makeFormatter(_ options: ISO8601DateFormatter.Options) -> ISO8601DateFormatter {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = options
        formatter.timeZone = TimeZone(identifier: "UTC")
        return formatter
    }
}
