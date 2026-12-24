import UIKit
import UserNotifications

/// The local notification that tells the user a recording was interrupted
/// while they were not looking at the app, as Android's
/// `RecorderNotifications.postInterrupted`. Tapping it opens the app, where
/// the recording can be resumed.
@MainActor
enum RecordingNotices {
    private static let interruptedIdentifier = "recordingInterrupted"

    nonisolated private static let log = AppLogger.make(category: "RecordingNotices")

    /// Whether the user allows notifications. iOS shows its prompt the first
    /// time only; later calls return the answer at once.
    static func requestAuthorization() async -> Bool {
        do {
            return try await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound])
        } catch {
            log.error("Could not ask for notifications: \(error.localizedDescription, privacy: .private)")
            return false
        }
    }

    /// Posts the alert, unless the app is in front and shows the error itself.
    /// iOS drops it when the user did not allow notifications.
    static func postInterrupted() {
        guard UIApplication.shared.applicationState != .active else {
            return
        }
        let content = UNMutableNotificationContent()
        content.title = String(localized: "Recording interrupted")
        content.body = String(localized: "Tap to resume")
        content.sound = .default
        let request = UNNotificationRequest(identifier: interruptedIdentifier, content: content, trigger: nil)
        UNUserNotificationCenter.current().add(request) { error in
            if let error {
                log.error("Could not post a recording alert: \(error.localizedDescription, privacy: .private)")
            }
        }
    }

    /// Removes the alert once [session], the stored recording, makes it
    /// outdated.
    static func sessionDidChange(_ session: ActiveActivitySessionData?) {
        guard isInterruptionOver(session) else {
            return
        }
        UNUserNotificationCenter.current().removeDeliveredNotifications(withIdentifiers: [interruptedIdentifier])
    }

    /// Whether the recording runs again, was finished or is gone. A failed or
    /// paused one still waits for the user.
    static func isInterruptionOver(_ session: ActiveActivitySessionData?) -> Bool {
        return session?.status != ActiveActivitySessionData.statusFailed
            && session?.status != ActiveActivitySessionData.statusPaused
    }
}
