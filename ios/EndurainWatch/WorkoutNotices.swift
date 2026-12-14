import UserNotifications

/// Local notifications about a workout the user did not end on the watch,
/// as the Wear OS app posts (`WorkoutNotices`).
enum WorkoutNotices {
    private static let endedEarlyIdentifier = "workoutEndedEarly"

    nonisolated static let log = AppLogger.make(category: "WorkoutNotices")

    /// Asks once for permission to notify; later calls return at once.
    static func requestAuthorization() async {
        do {
            _ = try await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound])
        } catch {
            log.error("Could not ask for notifications: \(error.localizedDescription, privacy: .private)")
        }
    }

    /// Tells the user a workout HealthKit no longer ran was queued for the
    /// iPhone, since they may not be looking at the watch.
    static func postEndedEarly() {
        let content = UNMutableNotificationContent()
        content.title = String(localized: "Workout ended early")
        content.body = String(localized: "It was saved and will be sent to your iPhone.")
        content.sound = .default
        let request = UNNotificationRequest(identifier: endedEarlyIdentifier, content: content, trigger: nil)
        UNUserNotificationCenter.current().add(request) { error in
            if let error {
                log.error("Could not post a workout alert: \(error.localizedDescription, privacy: .private)")
            }
        }
    }
}
