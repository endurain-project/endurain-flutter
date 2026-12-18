import SwiftUI

extension View {
    /// Marks a lap on a double tap while the workout runs, as the Workout
    /// app marks a segment; VoiceOver offers it as an action instead.
    func lapOnDoubleTap() -> some View {
        modifier(LapOnDoubleTap())
    }
}

private struct LapOnDoubleTap: ViewModifier {
    @Environment(WorkoutManager.self) private var workout

    func body(content: Content) -> some View {
        if workout.phase == .running {
            content
                .contentShape(Rectangle())
                .onTapGesture(count: 2) { workout.lap() }
                // Keeps the page's lines apart for VoiceOver, with the action on the page.
                .accessibilityElement(children: .contain)
                .accessibilityAction(named: Text("Mark Lap")) { workout.lap() }
        } else {
            content
        }
    }
}

/// The running lap, as on the Wear OS Laps page: its number, moving time and,
/// when the watch measured its distance, its average pace or speed and
/// distance; then the time of the lap before it.
struct LapsView: View {
    @Environment(WorkoutManager.self) private var workout
    @Environment(\.isLuminanceReduced) private var isLuminanceReduced

    var body: some View {
        let usesMiles = WorkoutFormat.usesMiles(phoneChoice: WorkoutGlanceStore.shared.load().usesMiles)
        TimelineView(.periodic(from: .now, by: isLuminanceReduced ? 60 : 1)) { context in
            if let type = workout.activityType,
               let display = WorkoutLapDisplay(laps: workout.laps(at: context.date), activityType: type, imperial: usesMiles) {
                VStack(alignment: .leading, spacing: 0) {
                    Text(display.title)
                        .font(.system(.headline, design: .rounded))
                        .foregroundStyle(.yellow)
                    MetricLine(line: .init(value: display.time))
                        .accessibilityLabel(Text("Lap time"))
                        .accessibilityValue(Text(WorkoutFormat.spokenDuration(TimeInterval(display.seconds))))
                    if let paceOrSpeed = display.paceOrSpeed {
                        MetricLine(line: paceOrSpeed)
                            .accessibilityLabel(display.showsPace ? Text("Pace") : Text("Speed"))
                            .accessibilityValue(Text(paceOrSpeed.spokenValue))
                    }
                    if let distance = display.distance {
                        MetricLine(line: distance)
                            .accessibilityLabel(Text("Distance"))
                            .accessibilityValue(Text(distance.spokenValue))
                    }
                    if let lastLap = display.lastLap {
                        Text(lastLap)
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }
}

/// The laps of a finished workout, one line each: its number, time and, when
/// the watch measured it, its distance.
struct SummaryLapsView: View {
    let laps: [WorkoutLap]

    var body: some View {
        let usesMiles = WorkoutFormat.usesMiles(phoneChoice: WorkoutGlanceStore.shared.load().usesMiles)
        VStack(alignment: .leading, spacing: 4) {
            Text("Laps")
                .font(.headline)
            ForEach(laps, id: \.number) { lap in
                let card = WorkoutAlertCard(lap, imperial: usesMiles)
                HStack {
                    Text(card.title)
                        .foregroundStyle(.secondary)
                    Spacer()
                    Text(card.value)
                    if let detail = card.detail {
                        Text(detail)
                    }
                }
                .font(.system(.footnote, design: .rounded).monospacedDigit())
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(Text(card.title))
                .accessibilityValue(Text(card.spokenValue))
            }
        }
    }
}
