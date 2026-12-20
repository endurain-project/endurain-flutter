import AppIntents

// The Action button of an Apple Watch Ultra, once Endurain is chosen in
// Settings > Action Button > Workout: the first press starts a workout, a
// press while it is recorded marks a lap (the donated MarkLapIntent), and
// the Action and side buttons together pause and resume it. The intents run
// in the watch app, which owns the workout session.

// The names and symbols are those of `title` and `symbolName`
// (WorkoutFormat.swift), written out because App Intents reads this table
// from the source at build time.
extension WatchActivityType: AppEnum {
    static let typeDisplayRepresentation: TypeDisplayRepresentation = "Activity"
    static let caseDisplayRepresentations: [WatchActivityType: DisplayRepresentation] = [
        .run: DisplayRepresentation(title: "Run", image: .init(systemName: "figure.run")),
        .trailRun: DisplayRepresentation(title: "Trail run", image: .init(systemName: "mountain.2")),
        .trackRun: DisplayRepresentation(title: "Track run", image: .init(systemName: "figure.track.and.field")),
        .ride: DisplayRepresentation(title: "Ride", image: .init(systemName: "figure.outdoor.cycle")),
        .gravelRide: DisplayRepresentation(title: "Gravel ride", image: .init(systemName: "bicycle")),
        .mtbRide: DisplayRepresentation(title: "Mountain bike ride", image: .init(systemName: "bicycle.circle")),
        .commutingRide: DisplayRepresentation(title: "Commuting ride", image: .init(systemName: "briefcase")),
        .ebikeRide: DisplayRepresentation(title: "E-bike ride", image: .init(systemName: "bolt")),
        .ebikeMountainRide: DisplayRepresentation(title: "E-mountain bike ride", image: .init(systemName: "bolt.circle")),
        .walk: DisplayRepresentation(title: "Walk", image: .init(systemName: "figure.walk")),
        .hike: DisplayRepresentation(title: "Hike", image: .init(systemName: "figure.hiking")),
        .snowShoeing: DisplayRepresentation(title: "Snowshoeing", image: .init(systemName: "snowflake")),
        .sailing: DisplayRepresentation(title: "Sailing", image: .init(systemName: "figure.sailing")),
        .rowing: DisplayRepresentation(title: "Rowing", image: .init(systemName: "figure.rower")),
        .kayaking: DisplayRepresentation(title: "Kayaking", image: .init(systemName: "oar.2.crossed")),
        .standUpPaddling: DisplayRepresentation(title: "Stand-up paddling", image: .init(systemName: "water.waves")),
        .surf: DisplayRepresentation(title: "Surfing", image: .init(systemName: "figure.surfing")),
        .windsurf: DisplayRepresentation(title: "Windsurfing", image: .init(systemName: "wind")),
        .openWaterSwimming: DisplayRepresentation(title: "Open water swim", image: .init(systemName: "figure.open.water.swim")),
        .alpineSki: DisplayRepresentation(title: "Alpine skiing", image: .init(systemName: "figure.skiing.downhill")),
        .nordicSki: DisplayRepresentation(title: "Cross-country skiing", image: .init(systemName: "figure.skiing.crosscountry")),
        .snowboard: DisplayRepresentation(title: "Snowboarding", image: .init(systemName: "figure.snowboarding")),
        .iceSkate: DisplayRepresentation(title: "Ice skating", image: .init(systemName: "figure.skating")),
        .inlineSkating: DisplayRepresentation(title: "Inline skating", image: .init(systemName: "figure.skating")),
        .other: DisplayRepresentation(title: "Other", image: .init(systemName: "figure.mixed.cardio")),
    ]
}

/// Starts a workout of the chosen activity, as its button on the start
/// screen does, countdown included.
struct StartEndurainWorkoutIntent: StartWorkoutIntent {
    static let title: LocalizedStringResource = "Start Workout"

    @Parameter(title: "Activity")
    var workoutStyle: WatchActivityType

    static var suggestedWorkouts: [StartEndurainWorkoutIntent] {
        return WatchActivityType.allCases.map { StartEndurainWorkoutIntent(style: $0) }
    }

    var displayRepresentation: DisplayRepresentation {
        return Self.caseDisplayRepresentation(workoutStyle)
    }

    init() {}

    @MainActor
    func perform() async throws -> some IntentResult {
        await WorkoutManager.shared.start(workoutStyle)
        return .result()
    }

    private static func caseDisplayRepresentation(_ type: WatchActivityType) -> DisplayRepresentation {
        return WatchActivityType.caseDisplayRepresentations[type] ?? DisplayRepresentation(title: "Start Workout")
    }
}

/// Marks a lap, as the Lap button does. Donated while a workout is
/// recorded, so the Action button's next press runs it.
struct MarkLapIntent: AppIntent {
    static let title: LocalizedStringResource = "Mark Lap"

    @MainActor
    func perform() async throws -> some IntentResult {
        WorkoutManager.shared.lap()
        return .result()
    }
}

struct PauseEndurainWorkoutIntent: PauseWorkoutIntent {
    static let title: LocalizedStringResource = "Pause Workout"

    @MainActor
    func perform() async throws -> some IntentResult {
        WorkoutManager.shared.pause()
        return .result()
    }
}

struct ResumeEndurainWorkoutIntent: ResumeWorkoutIntent {
    static let title: LocalizedStringResource = "Resume Workout"

    @MainActor
    func perform() async throws -> some IntentResult {
        WorkoutManager.shared.resume()
        return .result()
    }
}
