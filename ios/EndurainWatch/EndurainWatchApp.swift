import SwiftUI
import UserNotifications
import WatchKit

@main
struct EndurainWatchApp: App {
    @WKApplicationDelegateAdaptor(WatchAppDelegate.self) private var appDelegate

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(WorkoutManager.shared)
                .environment(PhoneLink.shared)
        }
    }
}

final class WatchAppDelegate: NSObject, WKApplicationDelegate, UNUserNotificationCenterDelegate {
    func applicationDidFinishLaunching() {
        // Set before the restore, which may post a notice.
        UNUserNotificationCenter.current().delegate = self
        WorkoutGlanceStore.shared.moveLastWorkoutOutOfSettings()
        PhoneLink.shared.activate()
        WorkoutManager.shared.restoreUnfinishedRecording()
    }

    func applicationDidBecomeActive() {
        PhoneLink.shared.sendPending()
    }

    func handleActiveWorkoutRecovery() {
        WorkoutManager.shared.recoverActiveWorkout()
    }

    /// Shows a workout notice while the app is open too: the restore posts it
    /// as the app launches.
    nonisolated func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification
    ) async -> UNNotificationPresentationOptions {
        return [.banner, .sound]
    }
}
