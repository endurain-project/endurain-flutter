import SwiftUI

/// The finished workouts the iPhone has not confirmed, by when they were
/// queued, as on Wear OS. They stay on the watch until it does; a tap offers
/// to delete one the iPhone will never take. Closes once none is left.
struct WaitingWorkoutsView: View {
    @Environment(PhoneLink.self) private var phoneLink
    @Environment(\.dismiss) private var dismiss
    @State private var picked: HandoffFileStore.Entry?

    var body: some View {
        List {
            Section {
                ForEach(phoneLink.waiting, id: \.sessionId) { workout in
                    Button(Self.queuedTime(workout)) {
                        picked = workout
                    }
                }
            } footer: {
                Text("The watch keeps these until Endurain on your iPhone has them. Tap one to delete it.")
            }
        }
        .navigationTitle("Waiting workouts")
        .confirmationDialog(
            "Delete this workout?",
            isPresented: Binding(get: { picked != nil }, set: { if !$0 { picked = nil } }),
            presenting: picked
        ) { workout in
            Button("Delete", role: .destructive) {
                Task { await phoneLink.delete(workout.sessionId) }
            }
            Button("Cancel", role: .cancel) {}
        } message: { workout in
            let warning = String(localized: "Your iPhone hasn't confirmed it, so it may never reach Endurain.")
            Text(verbatim: Self.queuedTime(workout) + "\n" + warning)
        }
        .onChange(of: phoneLink.waiting.isEmpty) { _, isEmpty in
            if isEmpty { dismiss() }
        }
    }

    /// Such as "Nov 27, 2026 at 10:42".
    private static func queuedTime(_ workout: HandoffFileStore.Entry) -> String {
        return workout.savedAt.formatted(date: .abbreviated, time: .shortened)
    }
}
