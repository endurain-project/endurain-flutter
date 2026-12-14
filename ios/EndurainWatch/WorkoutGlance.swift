import Foundation
import WidgetKit

/// What the complications and Smart Stack widget show: the last workout
/// queued for the iPhone, how many workouts wait for it, and the units the
/// iPhone app shows. The Wear OS app keeps the same for its tile and
/// complication (`WorkoutGlance`, `LastWorkoutPreferences`,
/// `WatchSettingsPreferences`).
struct WorkoutGlance: Codable, Equatable {
    struct LastWorkout: Codable, Equatable {
        let activityType: WatchActivityType
        let endedAt: Date
        let elapsedSeconds: TimeInterval
        let distanceMeters: Double?
    }

    var lastWorkout: LastWorkout?
    var waitingCount = 0

    /// Whether the iPhone app shows miles, as last received; nil before the
    /// iPhone sent its units (`WorkoutFormat.usesMiles`).
    var usesMiles: Bool?
}

/// Keeps the [WorkoutGlance] in the App Group the watch app shares with its
/// widget extension: the app writes it, the widget reads it. Every change
/// asks WidgetKit to reload the widget, so it is pushed rather than polled.
final class WorkoutGlanceStore: @unchecked Sendable {
    /// The App Group of the watch app and the widget extension.
    static let appGroup = "group.com.endurain.endurain.watchkitapp"

    // Nil only for the name of the global domain.
    static let shared = WorkoutGlanceStore(defaults: UserDefaults(suiteName: appGroup)!) {
        WidgetCenter.shared.reloadAllTimelines()
    }

    private static let key = "workoutGlance"

    // `UserDefaults` is documented as thread-safe but is not marked Sendable.
    private let defaults: UserDefaults
    private let onChange: @Sendable () -> Void

    init(defaults: UserDefaults, onChange: @escaping @Sendable () -> Void) {
        self.defaults = defaults
        self.onChange = onChange
    }

    /// The saved glance; empty before the first workout. One that cannot be
    /// read (from a newer app version) reads as empty too.
    func load() -> WorkoutGlance {
        guard let data = defaults.data(forKey: Self.key) else { return WorkoutGlance() }
        return (try? JSONDecoder().decode(WorkoutGlance.self, from: data)) ?? WorkoutGlance()
    }

    func saveLastWorkout(_ workout: WorkoutGlance.LastWorkout) {
        update { $0.lastWorkout = workout }
    }

    func saveWaitingCount(_ count: Int) {
        update { $0.waitingCount = count }
    }

    func saveUsesMiles(_ usesMiles: Bool) {
        update { $0.usesMiles = usesMiles }
    }

    /// Saves and reloads the widget only when the glance changed. The app
    /// writes from the main actor only, so two updates never interleave.
    private func update(_ change: (inout WorkoutGlance) -> Void) {
        let current = load()
        var updated = current
        change(&updated)
        guard updated != current else { return }
        do {
            defaults.set(try JSONEncoder().encode(updated), forKey: Self.key)
        } catch {
            Self.log.error("Could not save the workout glance: \(error.localizedDescription, privacy: .private)")
            return
        }
        onChange()
    }

    private static let log = AppLogger.make(category: "WorkoutGlanceStore")
}
