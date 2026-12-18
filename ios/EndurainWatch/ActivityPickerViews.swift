import SwiftUI

/// Starts a workout of [type], the same from the start screen's favorites
/// and from the list of every activity.
struct StartActivityButton: View {
    @Environment(WorkoutManager.self) private var workout
    let type: WatchActivityType

    var body: some View {
        Button {
            Task { await workout.start(type) }
        } label: {
            Label(type.title, systemImage: type.symbolName)
        }
        .disabled(workout.phase != .idle || workout.locationAccess == .denied)
    }
}

/// Every activity type, under the headers of its family in the order the
/// phone's picker lists them.
struct MoreActivitiesView: View {
    var body: some View {
        List {
            ForEach(WatchActivityType.Group.allCases, id: \.self) { group in
                Section(group.title) {
                    ForEach(WatchActivityType.allCases.filter { $0.group == group }, id: \.self) { type in
                        StartActivityButton(type: type)
                    }
                }
            }
        }
        .navigationTitle("More activities")
    }
}

extension WatchActivityType.Group {
    /// The section header, as the phone's picker shows it; the other family
    /// is headed like the other type.
    var title: LocalizedStringKey {
        switch self {
        case .running: return "Running"
        case .cycling: return "Cycling"
        case .walking: return "Walking & hiking"
        case .water: return "Water sports"
        case .winter: return "Winter sports"
        case .other: return "Other"
        }
    }
}
