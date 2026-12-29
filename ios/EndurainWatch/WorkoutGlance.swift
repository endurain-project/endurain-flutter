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
///
/// The last workout is health data, so it is a file of its own that device
/// backups leave out, which settings cannot be. The rest is in the settings.
final class WorkoutGlanceStore: @unchecked Sendable {
    /// The App Group of the watch app and the widget extension.
    static let appGroup = "group.com.endurain.endurain.watchkitapp"

    // Nil only for the name of the global domain.
    static let shared = WorkoutGlanceStore(
        defaults: UserDefaults(suiteName: appGroup)!,
        directory: sharedDirectory.appendingPathComponent("workout_glance", isDirectory: true)
    ) {
        WidgetCenter.shared.reloadAllTimelines()
    }

    /// The App Group's directory. A build without the App Group entitlement
    /// has none and cannot share the glance with its widget.
    private static var sharedDirectory: URL {
        return FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: appGroup)
            ?? WatchStorage.applicationSupportDirectory
    }

    private static let key = "workoutGlance"

    // `UserDefaults` is documented as thread-safe but is not marked Sendable.
    private let defaults: UserDefaults
    private let directory: URL
    private let onChange: @Sendable () -> Void

    init(defaults: UserDefaults, directory: URL, onChange: @escaping @Sendable () -> Void) {
        self.defaults = defaults
        self.directory = directory
        self.onChange = onChange
    }

    private var lastWorkoutFile: URL {
        return directory.appendingPathComponent("last_workout.json")
    }

    /// The saved glance; empty before the first workout. One that cannot be
    /// read (from a newer app version) reads as empty too.
    func load() -> WorkoutGlance {
        var glance = settings()
        // Until the app has moved it, the settings hold the last workout of an
        // earlier version.
        glance.lastWorkout = storedLastWorkout() ?? glance.lastWorkout
        return glance
    }

    /// `WorkoutGlance.usesMiles` alone, without reading the last workout's
    /// file, for the screens that ask each time they draw.
    var usesMiles: Bool? {
        return settings().usesMiles
    }

    private func settings() -> WorkoutGlance {
        guard let data = defaults.data(forKey: Self.key) else { return WorkoutGlance() }
        return (try? JSONDecoder().decode(WorkoutGlance.self, from: data)) ?? WorkoutGlance()
    }

    private func storedLastWorkout() -> WorkoutGlance.LastWorkout? {
        guard let data = try? Data(contentsOf: lastWorkoutFile) else { return nil }
        return try? JSONDecoder().decode(WorkoutGlance.LastWorkout.self, from: data)
    }

    /// Saves the last workout and reloads the widget when it changed. Writes
    /// a file, so call it off the main thread.
    func saveLastWorkout(_ workout: WorkoutGlance.LastWorkout) {
        guard workout != storedLastWorkout() else { return }
        do {
            try write(workout)
        } catch {
            Self.log.error("Could not save the last workout: \(error.localizedDescription, privacy: .private)")
            return
        }
        onChange()
    }

    /// Moves the last workout an earlier version kept in the settings to its
    /// file. One that cannot be written stays for the next launch. The app
    /// calls it at launch, before anything else uses the glance; it writes
    /// once per watch.
    func moveLastWorkoutOutOfSettings() {
        guard let workout = settings().lastWorkout else { return }
        do {
            // A workout saved since a move that failed is newer.
            if storedLastWorkout() == nil { try write(workout) }
        } catch {
            Self.log.error("Could not move the last workout: \(error.localizedDescription, privacy: .private)")
            return
        }
        update { $0.lastWorkout = nil }
    }

    private func write(_ workout: WorkoutGlance.LastWorkout) throws {
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        try WatchStorage.excludeFromBackup(directory)
        try JSONEncoder().encode(workout).write(to: lastWorkoutFile, options: .atomic)
    }

    func saveWaitingCount(_ count: Int) {
        update { $0.waitingCount = count }
    }

    func saveUsesMiles(_ usesMiles: Bool) {
        update { $0.usesMiles = usesMiles }
    }

    /// Saves the settings and reloads the widget only when they changed. The
    /// app writes them from the main actor only, so two updates never
    /// interleave.
    private func update(_ change: (inout WorkoutGlance) -> Void) {
        let current = settings()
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
