import Foundation
// Flutter's Objective-C headers carry no concurrency annotations; the method
// handlers run on the platform (main) thread.
@preconcurrency import Flutter

/// The channel's spoken cues outside a recording's lifecycle: the settings
/// preview and the start countdown. Neither touches the durable store, so
/// they run straight away instead of on the recorder's pipeline.
extension ActivityRecorderChannel {
    /// Speaks one sample announcement so the user can verify the device has a
    /// working speech engine, at an audible volume, in the expected language.
    /// Deliberately independent of the recorder lifecycle: it never touches the
    /// durable store, so a preview cannot disturb an in-progress recording.
    func handleSpeakPreview(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        let arguments = call.arguments as? [String: Any]
        if !Self.isSupportedVersion(arguments) {
            result(FlutterError(code: Self.errorVersion, message: "Unsupported payload version", details: nil))
            return
        }
        guard
            let announcements = arguments?["audioAnnouncements"] as? [String: Any],
            let state = AnnouncementStateData.fromStartArguments(announcements)
        else {
            result(FlutterError(code: Self.errorArgs, message: "Missing audioAnnouncements", details: nil))
            return
        }
        AudioAnnouncer.shared.speak(
            AnnouncementSpeechBuilder.buildPreview(state: state),
            duck: state.duckOtherAudio,
            languageTag: state.languageTag
        )
        result(nil)
    }

    /// Speaks one short start-countdown cue. Like the preview, it never
    /// touches the durable store.
    func handleSpeakCue(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        let arguments = call.arguments as? [String: Any]
        if !Self.isSupportedVersion(arguments) {
            result(FlutterError(code: Self.errorVersion, message: "Unsupported payload version", details: nil))
            return
        }
        guard
            let text = arguments?["text"] as? String,
            !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
            let languageTag = arguments?["languageTag"] as? String,
            !languageTag.isEmpty
        else {
            result(FlutterError(code: Self.errorArgs, message: "Missing text or languageTag", details: nil))
            return
        }
        let duck = arguments?["duckOtherAudio"] as? Bool ?? true
        AudioAnnouncer.shared.speak(text, duck: duck, languageTag: languageTag)
        result(nil)
    }
}
