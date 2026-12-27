import SwiftUI

struct RootView: View {
    @Environment(WorkoutManager.self) private var workout

    var body: some View {
        content
            .alert(
                "Endurain",
                isPresented: Binding(
                    get: { workout.errorMessage != nil },
                    set: { if !$0 { workout.dismissError() } }
                )
            ) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(workout.errorMessage ?? "")
            }
    }

    @ViewBuilder
    private var content: some View {
        switch workout.phase {
        case .idle, .starting:
            StartView()
        case .countingDown(let endsAt):
            CountdownView(endsAt: endsAt)
        case .running, .paused, .ending:
            ActiveWorkoutView()
        case .finished(let summary):
            SummaryView(summary: summary)
        }
    }
}

/// The phone's favorite activity types, a link to the list of every type,
/// and the countdown setting.
struct StartView: View {
    @Environment(WorkoutManager.self) private var workout
    @Environment(PhoneLink.self) private var phoneLink

    var body: some View {
        @Bindable var workout = workout
        return NavigationStack {
            List {
                Section {
                    ForEach(phoneLink.favoriteActivityTypes, id: \.self) { type in
                        StartActivityButton(type: type)
                    }
                    NavigationLink {
                        MoreActivitiesView()
                    } label: {
                        Label("More activities", systemImage: "ellipsis.circle")
                    }
                }
                Section {
                    Picker("Countdown", selection: $workout.countdownSeconds) {
                        ForEach(WorkoutCountdown.options, id: \.self) { seconds in
                            Text(Self.countdownLabel(seconds)).tag(seconds)
                        }
                    }
                    .disabled(workout.phase != .idle)
                } footer: {
                    Text("Time to get ready before recording starts.")
                }
                if let note = Self.locationNote(workout.locationAccess) {
                    Section {
                        Text(note)
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                }
                if !phoneLink.waiting.isEmpty {
                    Section {
                        NavigationLink {
                            WaitingWorkoutsView()
                        } label: {
                            Text("Waiting for Endurain on your iPhone: \(phoneLink.waiting.count)")
                                .font(.footnote)
                        }
                    }
                }
            }
            .navigationTitle("Endurain")
        }
    }

    /// Why a workout does not start, while location access stops it.
    private static func locationNote(_ access: WorkoutLocationAccess) -> LocalizedStringKey? {
        switch access {
        case .denied:
            return "Location is off for Endurain. Turn it on in Settings to record a workout."
        case .approximate:
            return "Endurain needs precise location to record a workout."
        case .allowed, .notAsked:
            return nil
        }
    }

    private static func countdownLabel(_ seconds: Int) -> LocalizedStringKey {
        return seconds == 0 ? "Off" : "\(seconds) s"
    }
}

/// Counts down to the start of a workout. The watch taps the wrist for the
/// last seconds and once more when recording starts (see `WorkoutManager`).
struct CountdownView: View {
    @Environment(WorkoutManager.self) private var workout
    let endsAt: Date
    @Environment(\.isLuminanceReduced) private var isLuminanceReduced
    @ScaledMetric(relativeTo: .largeTitle) private var countdownFontSize: CGFloat = 64

    var body: some View {
        // The always-on display refreshes about once a second at most.
        TimelineView(.periodic(from: .now, by: isLuminanceReduced ? 1 : 0.25)) { context in
            let remaining = WorkoutCountdown.remainingSeconds(until: endsAt, now: context.date)
            VStack(spacing: 6) {
                if let type = workout.activityType {
                    Label(type.title, systemImage: type.symbolName)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
                Text("\(remaining)")
                    .font(.system(size: countdownFontSize, weight: .bold, design: .rounded).monospacedDigit())
                    .contentTransition(.numericText(countsDown: true))
                    .accessibilityLabel(Text("Seconds left: \(remaining)"))
                if let note = WorkoutMetricsDisplay.countdownNote(
                    gps: workout.signals.gps(at: context.date),
                    isLocationDenied: workout.isLocationDenied
                ) {
                    NoteText(note: note)
                }
                HStack {
                    Button {
                        workout.cancelCountdown()
                    } label: {
                        Image(systemName: "xmark")
                    }
                    .accessibilityLabel(Text("Cancel"))
                    Button {
                        workout.skipCountdown()
                    } label: {
                        Image(systemName: "play.fill")
                    }
                    .tint(.green)
                    .accessibilityLabel(Text("Start now"))
                }
            }
        }
    }
}

struct ActiveWorkoutView: View {
    @Environment(WorkoutManager.self) private var workout
    @State private var page = 1
    @State private var confirmingEnd = false

    var body: some View {
        NavigationStack {
            // Vertical pages, so the Digital Crown moves between them.
            TabView(selection: $page) {
                controls.tag(0)
                MetricsView().lapOnDoubleTap().tag(1)
                LapsView().lapOnDoubleTap().tag(2)
            }
            .tabViewStyle(.verticalPage)
            .navigationTitle(workout.activityType.map { Text($0.title) } ?? Text(verbatim: ""))
        }
        .onChange(of: workout.phase) { _, phase in
            // Show the metrics again after resuming.
            if phase == .running {
                page = 1
            }
        }
        .onChange(of: workout.splitAlerts.shown) { _, alert in
            // A lap marked on the controls page shows its card on the metrics.
            if case .lap = alert, page == 0 {
                page = 1
            }
        }
    }

    /// Lap on a row of its own above Pause and End, so a press meant for one
    /// does not land on another; End asks first.
    private var controls: some View {
        VStack(spacing: 8) {
            Button {
                workout.lap()
            } label: {
                Label("Lap", systemImage: "flag.fill")
            }
            .disabled(workout.phase != .running)
            HStack(spacing: 8) {
                if workout.phase == .paused {
                    Button {
                        workout.resume()
                    } label: {
                        Label("Resume", systemImage: "play.fill")
                    }
                    .tint(.green)
                } else {
                    Button {
                        workout.pause()
                    } label: {
                        Label("Pause", systemImage: "pause.fill")
                    }
                    .tint(.yellow)
                    .disabled(workout.phase != .running)
                }
                Button(role: .destructive) {
                    confirmingEnd = true
                } label: {
                    Label("End", systemImage: "xmark")
                }
                .disabled(workout.phase == .ending)
            }
            // The row has room for the symbols; VoiceOver still reads the titles.
            .labelStyle(.iconOnly)
        }
        .confirmationDialog("End this workout?", isPresented: $confirmingEnd) {
            Button("End Workout", role: .destructive) {
                workout.end()
            }
            Button("Cancel", role: .cancel) {}
        }
    }
}

/// The five metrics of a running workout, large enough to read at a glance,
/// and one note below them. The lines share the page's height and shrink
/// to fit it on the smaller watches. A split or lap card takes their place
/// for a few seconds after a split or a lap, except on the always-on display.
struct MetricsView: View {
    @Environment(WorkoutManager.self) private var workout
    @Environment(\.isLuminanceReduced) private var isLuminanceReduced

    var body: some View {
        // Read with the view, not on every tick of the timeline below.
        let usesMiles = WorkoutFormat.usesMiles(phoneChoice: WorkoutGlanceStore.shared.load().usesMiles)
        if !isLuminanceReduced, let alert = workout.splitAlerts.shown {
            AlertCardView(card: WorkoutAlertCard(alert, imperial: usesMiles))
        } else {
            metrics(usesMiles: usesMiles)
        }
    }

    private func metrics(usesMiles: Bool) -> some View {
        // The always-on display refreshes once a minute, so it shows whole
        // minutes and the timeline does not wake the app every second.
        TimelineView(.periodic(from: .now, by: isLuminanceReduced ? 60 : 1)) { context in
            if let state = workout.metricsState(at: context.date) {
                let display = WorkoutMetricsDisplay(
                    state,
                    alwaysOn: isLuminanceReduced,
                    imperial: usesMiles
                )
                VStack(alignment: .leading, spacing: 0) {
                    MetricLine(line: .init(value: display.time), color: timeColor)
                        .accessibilityLabel(Text("Elapsed time"))
                        .accessibilityValue(Text(WorkoutFormat.spokenDuration(state.elapsedSeconds)))
                    MetricLine(line: display.paceOrSpeed)
                        .accessibilityLabel(display.showsPace ? Text("Pace") : Text("Speed"))
                        .accessibilityValue(Text(display.paceOrSpeed.spokenValue))
                    MetricLine(line: display.heartRate, color: .red)
                        .accessibilityLabel(Text("Heart rate"))
                        .accessibilityValue(Text(display.heartRate.spokenValue))
                    MetricLine(line: display.distance)
                        .accessibilityLabel(Text("Distance"))
                        .accessibilityValue(Text(WorkoutFormat.spokenDistance(state.distanceMeters, usesMiles: usesMiles)))
                    MetricLine(line: display.calories)
                        .accessibilityLabel(Text("Calories"))
                        .accessibilityValue(Text(display.calories.spokenValue))
                    if let note = display.note {
                        NoteText(note: note)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }

    private var timeColor: Color {
        return workout.phase == .paused ? .secondary : .yellow
    }
}

/// The split or lap just completed: "Split N" over its time or distance, or
/// "Lap N" over its time and distance.
struct AlertCardView: View {
    let card: WorkoutAlertCard
    @ScaledMetric(relativeTo: .title) private var valueSize: CGFloat = 40

    var body: some View {
        VStack(spacing: 4) {
            Text(card.title)
                .font(.system(.headline, design: .rounded))
                .foregroundStyle(.yellow)
            Text(card.value)
                .font(.system(size: valueSize, weight: .semibold, design: .rounded).monospacedDigit())
                .lineLimit(1)
                .minimumScaleFactor(0.5)
            if let detail = card.detail {
                Text(detail)
                    .font(.system(.title3, design: .rounded).monospacedDigit())
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(card.title))
        .accessibilityValue(Text(card.spokenValue))
    }
}

/// One metric: the number in a large rounded font, the unit smaller after it.
struct MetricLine: View {
    let line: WorkoutMetricsDisplay.Line
    var color: Color = .primary
    @ScaledMetric(relativeTo: .title2) private var valueSize: CGFloat = 32

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 3) {
            Text(line.value)
                .font(.system(size: valueSize, weight: .semibold, design: .rounded).monospacedDigit())
                .foregroundStyle(color)
            if let unit = line.unit {
                Text(unit)
                    .font(.system(.footnote, design: .rounded).weight(.medium))
                    .foregroundStyle(.secondary)
            }
        }
        .lineLimit(1)
        .minimumScaleFactor(0.5)
        .frame(maxHeight: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}

extension WorkoutMetricsDisplay.Line {
    init(value: String) {
        self.init(value: value, unit: nil)
    }
}

/// A note below the metrics or the countdown, on one short line.
struct NoteText: View {
    let note: WorkoutMetricsDisplay.Note

    var body: some View {
        Text(note.text)
            .font(.footnote)
            .foregroundStyle(note == .autoPaused ? .yellow : .secondary)
            .lineLimit(1)
            .minimumScaleFactor(0.7)
    }
}

struct SummaryView: View {
    @Environment(WorkoutManager.self) private var workout
    let summary: WorkoutManager.Summary

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 8) {
                Label("Workout saved", systemImage: "checkmark.circle.fill")
                    .foregroundStyle(.green)
                Text(WorkoutFormat.duration(summary.elapsedSeconds))
                    .font(.system(.title2, design: .rounded).monospacedDigit())
                if summary.distanceMeters != nil {
                    Text(WorkoutFormat.distance(
                        summary.distanceMeters,
                        usesMiles: WorkoutFormat.usesMiles(phoneChoice: WorkoutGlanceStore.shared.load().usesMiles)
                    ))
                        .font(.system(.title3, design: .rounded).monospacedDigit())
                }
                if let calories = WorkoutFormat.calories(summary.caloriesKilocalories) {
                    Text("\(calories) kcal")
                        .font(.system(.title3, design: .rounded).monospacedDigit())
                }
                if !summary.laps.isEmpty {
                    SummaryLapsView(laps: summary.laps)
                }
                if summary.hasRoute {
                    Text("Endurain on your iPhone uploads it the next time it opens.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                } else {
                    Text("No GPS route was recorded. Endurain on your iPhone uploads it without a map the next time it opens.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
                if !summary.isSavedToHealth {
                    Text("Not saved to Health. Check Health access for Endurain.")
                        .font(.footnote)
                        .foregroundStyle(.yellow)
                }
                Button("Done") {
                    workout.dismissSummary()
                }
            }
        }
    }
}
