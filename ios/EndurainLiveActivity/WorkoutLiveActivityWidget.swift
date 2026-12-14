import ActivityKit
import SwiftUI
import WidgetKit

/// Draws the Live Activity of a recording on the Lock Screen and in the
/// Dynamic Island: the elapsed time, which the system keeps counting, and
/// the distance and pace or speed the app last reported.
///
/// Once a recording's activity is stale, the app is no longer recording, so
/// a note asking to open the app takes the place of the counter.
///
/// Every text comes from the app already localized, so the extension has no
/// strings of its own.
struct WorkoutLiveActivityWidget: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: WorkoutActivityAttributes.self) { context in
            LockScreenView(state: context.state, isLost: Self.isLost(context))
                .padding()
        } dynamicIsland: { context in
            let state = context.state
            let isLost = Self.isLost(context)
            return DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    MetricView(label: state.metrics.distanceLabel, value: state.metrics.distanceValue)
                }
                DynamicIslandExpandedRegion(.trailing) {
                    MetricView(label: state.metrics.speedLabel, value: state.metrics.speedValue)
                }
                DynamicIslandExpandedRegion(.center) {
                    TitleView(state: state, isLost: isLost)
                }
                DynamicIslandExpandedRegion(.bottom) {
                    if isLost {
                        StaleNote(state: state)
                    } else {
                        ElapsedTimeView(state: state)
                            .font(.system(.title, design: .rounded).weight(.semibold))
                    }
                }
            } compactLeading: {
                StatusIcon(state: state, isLost: isLost, isStandalone: true)
            } compactTrailing: {
                if isLost {
                    // No room for the note; the symbol before it stands for it.
                    Text(state.metrics.distanceValue)
                        .monospacedDigit()
                        .frame(maxWidth: 64)
                } else {
                    ElapsedTimeView(state: state)
                        .frame(maxWidth: 64)
                }
            } minimal: {
                StatusIcon(state: state, isLost: isLost, isStandalone: true)
            }
        }
    }

    /// Whether the app stopped refreshing a recording, which the counter
    /// would otherwise keep counting for.
    private static func isLost(_ context: ActivityViewContext<WorkoutActivityAttributes>) -> Bool {
        return context.isStale && !context.state.isPaused
    }
}

private struct LockScreenView: View {
    let state: WorkoutActivityAttributes.ContentState
    let isLost: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            TitleView(state: state, isLost: isLost)
            HStack(alignment: .lastTextBaseline, spacing: 16) {
                if isLost {
                    StaleNote(state: state)
                } else {
                    ElapsedTimeView(state: state)
                        .font(.system(.largeTitle, design: .rounded).weight(.semibold))
                }
                Spacer(minLength: 0)
                MetricView(label: state.metrics.distanceLabel, value: state.metrics.distanceValue)
                MetricView(label: state.metrics.speedLabel, value: state.metrics.speedValue)
            }
        }
    }
}

/// The activity type, followed by the paused label while paused.
private struct TitleView: View {
    let state: WorkoutActivityAttributes.ContentState
    let isLost: Bool

    var body: some View {
        HStack(spacing: 6) {
            StatusIcon(state: state, isLost: isLost, isStandalone: false)
            Text(state.metrics.title)
                .font(.headline)
            if state.isPaused {
                Text(state.metrics.pausedLabel)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.secondary)
            }
        }
        .lineLimit(1)
    }
}

/// The recorded time, counted by the system while recording and stopped at
/// the pause.
private struct ElapsedTimeView: View {
    let state: WorkoutActivityAttributes.ContentState

    var body: some View {
        Text(
            timerInterval: state.timerStart...Date.distantFuture,
            pauseTime: state.pausedAt,
            countsDown: false,
            showsHours: true
        )
        .monospacedDigit()
        .multilineTextAlignment(.trailing)
    }
}

/// Asks the user to open the app, in place of the counter.
private struct StaleNote: View {
    let state: WorkoutActivityAttributes.ContentState

    var body: some View {
        Text(state.metrics.staleLabel)
            .font(.headline)
            .lineLimit(2)
            .minimumScaleFactor(0.8)
    }
}

private struct MetricView: View {
    let label: String
    let value: String

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
            Text(value)
                .font(.headline)
                .monospacedDigit()
        }
        .lineLimit(1)
        .minimumScaleFactor(0.7)
        .accessibilityElement(children: .combine)
    }
}

/// Recording, paused or no longer refreshed by the app, as a symbol.
private struct StatusIcon: View {
    let state: WorkoutActivityAttributes.ContentState
    let isLost: Bool

    /// Whether no text next to the symbol says the same, as in the compact
    /// and minimal Dynamic Island; VoiceOver then reads the activity type and
    /// the paused label instead.
    let isStandalone: Bool

    var body: some View {
        Image(systemName: symbol)
            .foregroundStyle(state.isPaused || isLost ? Color.secondary : Color.red)
            .accessibilityHidden(!isStandalone)
            .accessibilityLabel(accessibilityText)
    }

    private var symbol: String {
        if isLost {
            return "exclamationmark.triangle.fill"
        }
        return state.isPaused ? "pause.fill" : "record.circle"
    }

    private var accessibilityText: String {
        if isLost {
            return "\(state.metrics.title), \(state.metrics.staleLabel)"
        }
        guard state.isPaused else {
            return state.metrics.title
        }
        return "\(state.metrics.title), \(state.metrics.pausedLabel)"
    }
}
