import CoreLocation
import Foundation

/// The app's `CLBackgroundActivitySession`, which keeps location updates
/// coming after the app is backgrounded and shows the system location
/// indicator.
///
/// iOS makes a session active only when it begins while the app is on screen;
/// an active one goes on in the background. A start countdown can end with
/// the phone locked, so the recording cannot begin its own session then: the
/// countdown's warm-up and the recording hold this same one, and it ends when
/// the last of them lets go.
@MainActor
final class RecordingBackgroundActivity {
    enum Holder {
        case warmUp
        case recording
    }

    static let shared = RecordingBackgroundActivity()

    /// Begins a session and returns what ends it.
    private let beginSession: () -> () -> Void
    private var endSession: (() -> Void)?
    private var holders: Set<Holder> = []

    init(
        beginSession: @escaping () -> () -> Void = {
            let session = CLBackgroundActivitySession()
            return { session.invalidate() }
        }
    ) {
        self.beginSession = beginSession
    }

    /// Holds the session for [holder], and begins it when nobody else does.
    func hold(for holder: Holder) {
        holders.insert(holder)
        if endSession == nil {
            endSession = beginSession()
        }
    }

    /// Lets go of the session for [holder]. Safe to call when it does not
    /// hold it.
    func release(for holder: Holder) {
        holders.remove(holder)
        guard holders.isEmpty else { return }
        endSession?()
        endSession = nil
    }
}
