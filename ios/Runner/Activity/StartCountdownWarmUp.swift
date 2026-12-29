import CoreLocation
import Foundation

/// Keeps the app running while the start countdown runs with the screen
/// locked.
///
/// iOS suspends an app soon after the screen locks unless it is doing
/// something allowed in the background, and nothing records during the
/// countdown. Running location updates is allowed, so this starts them with
/// its own manager and drops every fix: the app stays awake for the whole
/// countdown, and GPS has a fix by the time the recorder starts. It never
/// touches the durable session store.
///
/// A `CLLocationManager` rather than the recorder's live updates: those stop
/// while the device is stationary, which a phone set down for the countdown
/// usually is, and the app can then be suspended mid-countdown. Automatic
/// pausing is turned off here, so updates keep the app running.
///
/// Holds the `RecordingBackgroundActivity` from the start, while the user is
/// still looking at the app, so that the recording has an active session to go
/// on with when the countdown ends on a locked phone.
///
/// A safety timeout ends a warm-up nobody ended, so it cannot keep location
/// running in the background; see `timeoutSeconds`.
@MainActor
final class StartCountdownWarmUp: NSObject, CLLocationManagerDelegate {
    /// The longest countdown Dart allows (`StartCountdown.maxRemaining`).
    private static let maxCountdownSeconds = 600
    /// Slack past the countdown's end before the warm-up is ended anyway.
    private static let marginSeconds = 60

    private let manager: CLLocationManager
    private let backgroundActivity: RecordingBackgroundActivity
    private let sleep: (Duration) async throws -> Void
    private var isRunning = false
    private var timeout: Task<Void, Never>?

    init(
        manager: CLLocationManager = CLLocationManager(),
        backgroundActivity: RecordingBackgroundActivity = .shared,
        sleep: @escaping (Duration) async throws -> Void = { try await Task.sleep(for: $0) }
    ) {
        self.manager = manager
        self.backgroundActivity = backgroundActivity
        self.sleep = sleep
        super.init()
        manager.delegate = self
    }

    /// The safety timeout of a countdown of [countdownSeconds]: a minute past
    /// its end, or past the end of the longest countdown when the length is
    /// unknown. Mirrors Android's `WarmUpPolicy`.
    static func timeoutSeconds(countdownSeconds: Int?) -> Int {
        let countdown = countdownSeconds ?? maxCountdownSeconds
        return min(max(countdown, 0), maxCountdownSeconds) + marginSeconds
    }

    /// Starts the warm-up of a countdown of [countdownSeconds]. Does nothing
    /// when location is not authorized: the recording asks for permission
    /// itself, and the countdown then just runs in the foreground. One that is
    /// still running goes on with the timeout of the new countdown.
    func begin(countdownSeconds: Int?) {
        guard !isRunning else {
            scheduleTimeout(countdownSeconds: countdownSeconds)
            return
        }
        let status = manager.authorizationStatus
        guard status == .authorizedAlways || status == .authorizedWhenInUse else {
            return
        }
        backgroundActivity.hold(for: .warmUp)
        manager.applyFitnessConfiguration(distanceFilter: kCLDistanceFilterNone)
        manager.pausesLocationUpdatesAutomatically = false
        manager.allowsBackgroundLocationUpdates = true
        manager.showsBackgroundLocationIndicator = true
        manager.startUpdatingLocation()
        isRunning = true
        scheduleTimeout(countdownSeconds: countdownSeconds)
    }

    private func scheduleTimeout(countdownSeconds: Int?) {
        timeout?.cancel()
        let duration = Duration.seconds(Self.timeoutSeconds(countdownSeconds: countdownSeconds))
        timeout = Task { [weak self, sleep] in
            try? await sleep(duration)
            guard !Task.isCancelled else { return }
            self?.end()
        }
    }

    /// Stops the warm-up. Safe to call when it is not running.
    func end() {
        guard isRunning else { return }
        isRunning = false
        timeout?.cancel()
        timeout = nil
        manager.stopUpdatingLocation()
        manager.allowsBackgroundLocationUpdates = false
        backgroundActivity.release(for: .warmUp)
    }

    nonisolated func locationManager(
        _ manager: CLLocationManager,
        didUpdateLocations locations: [CLLocation]
    ) {
        // Dropped on purpose: nothing is recorded before the countdown ends.
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {}
}
