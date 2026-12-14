import SwiftUI
import WidgetKit

/// The complications and Smart Stack widget of the watch app: workouts
/// waiting for the iPhone when there are any, otherwise the last workout,
/// or a start button before the first one. A tap opens the app. The Wear OS
/// app has the same in its tile and complication.
///
/// The watch app writes the [WorkoutGlance] and reloads the widget, so the
/// timeline holds one entry and never refreshes on its own.
@main
struct EndurainWatchWidgets: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "WorkoutGlance", provider: GlanceProvider()) { entry in
            GlanceView(glance: entry.glance)
                .containerBackground(.fill.tertiary, for: .widget)
        }
        .configurationDisplayName(Text(verbatim: "Endurain"))
        .description(Text("Your last workout and the workouts waiting for your iPhone."))
        .supportedFamilies([.accessoryCircular, .accessoryCorner, .accessoryRectangular, .accessoryInline])
    }
}

struct GlanceEntry: TimelineEntry {
    let date: Date
    let glance: WorkoutGlance
}

struct GlanceProvider: TimelineProvider {
    /// Shown in the gallery and while the widget loads.
    static let preview = WorkoutGlance(
        lastWorkout: WorkoutGlance.LastWorkout(
            activityType: .run,
            endedAt: Date(),
            elapsedSeconds: 32 * 60 + 10,
            distanceMeters: 5_200
        ),
        waitingCount: 0
    )

    func placeholder(in context: Context) -> GlanceEntry {
        return GlanceEntry(date: Date(), glance: Self.preview)
    }

    func getSnapshot(in context: Context, completion: @escaping (GlanceEntry) -> Void) {
        let glance = context.isPreview ? Self.preview : WorkoutGlanceStore.shared.load()
        completion(GlanceEntry(date: Date(), glance: glance))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<GlanceEntry>) -> Void) {
        let entry = GlanceEntry(date: Date(), glance: WorkoutGlanceStore.shared.load())
        completion(Timeline(entries: [entry], policy: .never))
    }
}

struct GlanceView: View {
    @Environment(\.widgetFamily) private var family
    let glance: WorkoutGlance

    var body: some View {
        switch family {
        case .accessoryCircular:
            circular
        case .accessoryCorner:
            Image(systemName: symbolName)
                .font(.title2)
                .widgetLabel { inlineText }
                .accessibilityLabel(inlineText)
        case .accessoryInline:
            inlineText
        default:
            rectangular
        }
    }

    private var symbolName: String {
        return glance.lastWorkout?.activityType.symbolName ?? "figure.run"
    }

    @ViewBuilder
    private var circular: some View {
        if glance.waitingCount > 0 {
            VStack(spacing: 0) {
                Image(systemName: "iphone.and.arrow.forward")
                    .font(.footnote)
                Text(glance.waitingCount, format: .number)
                    .font(.system(.title3, design: .rounded).weight(.semibold))
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(Text("Waiting to sync: \(glance.waitingCount)"))
        } else {
            ZStack {
                AccessoryWidgetBackground()
                Image(systemName: symbolName)
                    .font(.title2)
                    .widgetAccentable()
            }
            .accessibilityLabel(Text("Start workout"))
        }
    }

    private var rectangular: some View {
        VStack(alignment: .leading, spacing: 1) {
            Text(verbatim: "Endurain")
                .font(.headline)
                .widgetAccentable()
            if let last = glance.lastWorkout {
                Label(last.activityType.title, systemImage: last.activityType.symbolName)
                    .font(.footnote)
                Text(metrics(last))
                    .font(.system(.footnote, design: .rounded).monospacedDigit())
            } else {
                Text("No workouts yet")
                    .font(.footnote)
            }
            if glance.waitingCount > 0 {
                Text("Waiting to sync: \(glance.waitingCount)")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// "To sync: 2", "Run · 5.20 km", or "Start workout".
    private var inlineText: Text {
        if glance.waitingCount > 0 {
            return Text("To sync: \(glance.waitingCount)")
        }
        guard let last = glance.lastWorkout else {
            return Text("Start workout")
        }
        return Text(last.activityType.title) + Text(verbatim: " · " + headline(last))
    }

    /// The distance when known, otherwise the duration.
    private func headline(_ last: WorkoutGlance.LastWorkout) -> String {
        return last.distanceMeters.map { distance($0) } ?? WorkoutFormat.duration(last.elapsedSeconds)
    }

    /// The distance (when known), duration and day, such as "5.20 km · 32:10 · Nov 27".
    private func metrics(_ last: WorkoutGlance.LastWorkout) -> String {
        return [
            last.distanceMeters.map { distance($0) },
            WorkoutFormat.duration(last.elapsedSeconds),
            last.endedAt.formatted(.dateTime.month(.abbreviated).day()),
        ]
        .compactMap { $0 }
        .joined(separator: " · ")
    }

    /// In the units the iPhone app shows (`WorkoutFormat.usesMiles`).
    private func distance(_ meters: Double) -> String {
        return WorkoutFormat.distance(meters, usesMiles: WorkoutFormat.usesMiles(phoneChoice: glance.usesMiles))
    }
}
