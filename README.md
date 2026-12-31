<div align="center">
  <img src="assets/logo/brand_logo_light_theme.png" width="128" height="128">

  # Endurain mobile app

  [![License](https://img.shields.io/badge/license-AGPL--3.0-blue)](LICENSE)
  [![Trademark Policy](https://img.shields.io/badge/trademark-Endurain%E2%84%A2-blue)](TRADEMARK.md)

  **Mobile companion app for Endurain fitness tracking service**  
  Visit Endurain's [Mastodon profile](https://fosstodon.org/@endurain) and [Discord server](https://discord.gg/6VUjUq2uZR).

  <p>
    <i>Cross-platform mobile app for iOS and Android</i>
  </p>
</div>

## Table of Contents

- [What is Endurain mobile app?](#what-is-endurain-mobile-app)
- [Current Features](#current-features)
- [Tech Stack](#tech-stack)
- [Getting Started](#getting-started)
- [Health Platform Permissions](#health-platform-permissions)
- [SSO/OAuth Callback](#ssooauth-callback)
- [Private Certificate Authorities](#private-certificate-authorities)
- [Local Diagnostics](#local-diagnostics)
- [Manual QA Checklists](#manual-qa-checklists)
- [Development Workflow](#development-workflow)
- [Building from Source](#building-from-source)
- [Project Structure](#project-structure)
- [Local Activity Storage Design](#local-activity-storage-design)
- [Contributing](#contributing)
- [License](#license)
- [Trademark Notice](#trademark-notice)

## What is Endurain mobile app?

Endurain mobile app is the official companion app for [Endurain](https://github.com/endurain-project/endurain), a self-hosted fitness tracking service. Built with Flutter, it provides a native mobile experience for tracking your fitness activities while maintaining full control over your data.

The app is designed with privacy in mind, connecting directly to your self-hosted Endurain server. It has no analytics or advertising. Map images come from the tile server your Endurain server or you have set, and from OpenStreetMap by default. Crash reports are sent to Endurain only if you turn them on.

## Current Features

✅ **Authentication**
- Secure login to your Endurain server with PKCE-backed token exchange
- SSO/OAuth support with PKCE (Authentik, Keycloak, Authelia, PocketID, Casdoor, etc.)
- Two-factor authentication (MFA) support
- Auto-redirect for single SSO provider configurations
- Server URL configuration with automatic settings detection
- Server discovery: a domain that serves `{"url": "https://endurain.example.com"}` at `/.well-known/endurain` can be entered in place of the server's own address. An `https` domain must name an `https` server
- Access-token refresh and local session restoration

✅ **Map Integration**
- Real-time location display on OpenStreetMap
- Location lock/unlock with visual indicators (filled/outline arrow icons)
- Auto-centering map when location is locked
- Configurable map tile server
- Directional compass heading indicator
- Platform-adaptive UI (Cupertino for iOS, Material for Android)
- A lasting "Not secure (HTTP)" indicator for servers reached over plain HTTP

✅ **Activity Recording**
- Activity type selection for running, riding, walking, hiking, and other activities
- Start, pause, resume, stop, and discard recording controls directly on the map
- Live activity statistics for duration, distance, speed, and live heart rate when a Bluetooth sensor is connected, or, on iPhones with iOS 26 or newer, from Apple Health through a temporary workout session that is never saved
- Optional start countdown (with a spoken option) and movement-based auto-pause, both configured in Settings
- Recordings saved to Apple Health (iPhone) or Health Connect (Android) with their route, distance, pauses and heart rate, including Wear OS workouts that reach the phone; turned on or off under "Save to health" in Settings. Failed saves are retried with a growing wait, and heart rate is added only when Health has none for the workout's time
- Metric or imperial units, chosen in Settings
- GPS track capture with elapsed-time tracking across pauses and resumes
- Background location tracking while a recording is active, including Android foreground-service notification support and, on iOS, a background activity session that needs only While Using location access
- A notification when a recording is interrupted while the app is not on screen (the notification permission of Android 13+ and iOS is requested right before the first recording or start countdown, not at launch)
- Location permission and disabled-location error handling, including app settings shortcut
- Stop confirmation flow with discard option
- GPX 1.1 generation from completed tracks
- Direct GPX upload to the Endurain activity import endpoint after a recording completes; a watch or Health Sync workout without a GPS route uploads as a TCX file instead
- Completed activity retention in private app storage (SQLite metadata store + GPX or TCX files), including local summary metadata, activity file availability, and upload state
- Non-destructive post-upload flow with `Done`, `View history`, retry, and explicit delete actions
- Richer local post-recording summary shown on the map when a recording completes, before or after upload: activity type, start time, moving time, elapsed time when it differs, distance, average pace/speed, max speed, elevation gain, average heart rate, power and cadence when recorded, and GPS point count. The values match the ones the server computes from the uploaded GPX, are persisted, and all but the sensor averages are also shown on the saved activity details screen
- Durable upload recovery: a finished activity is always saved locally first. Transient network, timeout, and server failures remain eligible for automatic recovery by an app-lifetime upload queue on app resume or restored connectivity. Validation, authentication, configuration, and missing-file failures stay available for explicit manual retry instead of looping on every resume. The retry state is persisted: after each transient failure the next attempt waits 1 minute, doubling up to 6 hours, or as long as the server's `Retry-After` asks when that is longer (also up to 6 hours), and survives app restarts. Until a `Retry-After` has passed the queue sends that server nothing else either. A failure every upload would share, such as an unreachable server, ends the uploads of that run, and the other activities stay pending without counting a failure. While the app is open, a timer set for the earliest due retry runs it without waiting for a resume or a connectivity change. Drain requests received during an active run trigger a follow-up scan so newly imported activities are not stranded
- Server values after an upload: the app reads the activity back (`GET /activities/{activity_id}`) and stores its metrics in the local record. A failed read keeps the values computed on the device
- Upload de-duplication: each upload carries the local activity id as a quoted `Idempotency-Key` request header, so the server recognizes an automatically retried upload instead of importing the activity twice
- Local activity history and details screens for completed recordings saved on the device, with incremental pagination
- Activity route preview map on the details screen, drawn from the retained GPX file on OpenStreetMap tiles (shown while the GPX is still stored on the device; a workout without GPS has no route)
- Manual activity file (GPX or TCX) export/share from the activity details screen via the OS share sheet
- Optional spoken progress announcements at distance or elapsed-time milestones, configured per activity type in **Settings > Audio Announcements**. Speech is produced entirely on-device (Android `TextToSpeech`, iOS `AVSpeechSynthesizer`) with no network access, announces distance, elapsed time, and lap plus overall pace or speed, and can duck other audio while speaking. Announcements keep playing while the recording is backgrounded: on Android the foreground-service recorder speaks them, while on iOS they use the audio background mode and the audio session is activated only around an utterance

✅ **Settings**
- Server configuration management
- Map tile server customization
- Persisted language selection with a system-default option
- Local activity history entry point and uploaded activity file retention preference
- Audio announcement preferences: master switch, audio ducking, and a per-activity-type distance or time interval
- Per-activity audio announcement preview that speaks one sample milestone, so a missing or muted device speech engine is detectable before starting an activity
- Device access overview for location and health-data permissions
- Bluetooth sensor pairing (heart rate, cycling power, cadence/speed) and connection status (Sensors screen)
- Health sync settings and optional automatic import on app resume
- Logged-in server and username summary
- Local diagnostics view with privacy-filtered crash context, recording breadcrumbs, copy, and clear actions
- Optional, opt-in remote crash reporting to Endurain's managed diagnostics service (`diagnostics.endurain.com`), independent of local diagnostics
- Session management with server-side logout attempt and secure local cleanup
- App version display

✅ **Health Tab**
- Today's sleep, resting heart rate, heart rate variability, weight, steps, water, fasting and bowel movements from the Endurain server, each with charts over 7, 30 or 90 days, a year or everything, and a list of its days
- Log, edit and delete entries, and set targets
- See every source of a day's value, set the order of the sources, and name them

✅ **Health Data Sync**
- Import workouts from Apple HealthKit on iOS and Health Connect on Android
- Review and request access to workouts, workout routes, heart rate, and, on Android, the distance of each workout
- Browse the last 30 days by default, or choose three months, six months, one year, all history, or a custom date range; older history is read in 30-day pages so wide searches do not become a single expensive platform query
- Select one or more eligible workouts, use `Select all` for the currently loaded page set, and commit them through one explicit import action; unavailable workouts remain informational rows without selection controls
- Review imported workouts for the active connection, including their local upload status, and open records that are still available on the device
- Restore an imported workout only when its local record is missing. Discovery is read-only and never clears provenance implicitly, so background sync cannot recreate an intentionally deleted activity without that explicit action
- Convert imported workouts to GPX, or to TCX with heart rate and distance when they have no route, and feed them into the same durable local upload queue used by GPS recording
- Prevent duplicate imports locally and use stable upload idempotency keys
- Optionally import new workouts automatically when the app resumes; each pass is incremental, starting from the last successful sync with a 48-hour overlap for late-arriving workouts, and never reaches back further than the default 30-day window
- Import daily health data (steps, sleep with the measurements of the night, weight and water) to the server, over a chosen range or automatically, with the days not imported yet, those imported and values the server refused
- Health-derived activity files and databases live in dedicated storage excluded from Android cloud backup and device transfer and from iOS backups (see [SECURITY.md](SECURITY.md)); imported data can be deleted from local activity history or reset from Health access settings
- Import provenance is scoped to the active connection profile, and health UI controllers are route-owned so imported rows and selections cannot survive a logout/login transition. A backend account UUID is still required before separate login profiles can safely share imported history across sign-out and
  sign-in cycles

✅ **External Sensors (Bluetooth)**
- Pair Bluetooth Low Energy heart-rate monitors, cycling power meters, and cycling or running cadence sensors from **Settings > Sensors**
- View live heart rate, power, and cadence measurements on the map and in recording statistics
- Sensor measurements are stamped onto recorded GPX track points when supported by the measurement type
- A remembered sensor reconnects automatically when the app opens, with a "searching" indicator and bounded retry, so it does not need re-pairing each session
- Sensor capture continues in the background during a recording: on Android the foreground-service recorder owns the connection, while on iOS the in-app connection is kept via the Bluetooth background mode
- Uses `universal_ble` (BSD-3-Clause, no Google Play Services, F-Droid compatible); the app requests the Bluetooth runtime permissions itself

✅ **User Experience**
- Multi-language support for 30 locales, including English and European Portuguese
- Dark/light theme support
- Secure local session storage
- Shared adaptive widget layer for Material and Cupertino controls
- Platform-native health controls: Material checkboxes for Android batch selection, whole-row selection with trailing checkmarks on iOS, switches only for immediate settings, accurate sport glyphs on both platforms, and tested dark-mode/200% text layouts
- Local SSO provider icon assets with remote icon fallback

## Tech Stack

- **Framework:** Flutter 3.50+ (Dart 3.14+)
- **Platforms:** iOS 17.0+ (with an Apple Watch app for watchOS 10.0+), Android 8.0+ (`minSdk` 26) and Wear OS 3+ (`minSdk` 30)
- **State Management:** Focused view-model controllers (extending `SafeNotifier`, a guarded `ChangeNotifier`) wired in a composition root (`AppServices`, `lib/app`); features receive their dependencies through constructors
- **UI Toolkit:** `material_ui` and `cupertino_ui`, the standalone Material and Cupertino packages, behind the adaptive widgets in `lib/shared/adaptive`
- **Navigation:** `go_router` for top-level, auth-guarded routing that redirects off the session state and is ready for deep links
- **Map Provider:** OpenStreetMap with `flutter_map` and `latlong2`; every map shows the tile source's attribution (the OpenStreetMap credit for the default source)
- **Location Services:** `geolocator`, including position streams and movement heading
- **Connectivity:** `connectivity_plus` to retry pending activity uploads when the network returns
- **File Sharing:** `share_plus` for the OS share sheet used by GPX file export
- **Secure Storage:** `flutter_secure_storage`
- **HTTP Client:** `http` for Endurain API communication and multipart uploads
- **SSO/OAuth:** `app_links` for deep-link callbacks, `url_launcher` for the system browser OAuth flow, and `flutter_svg` for provider icons
- **Health Data:** `health` for Apple HealthKit and Android Health Connect workout import
- **External Sensors:** `universal_ble` for Bluetooth Low Energy heart-rate monitors, cycling power meters, and cadence sensors (BSD-3-Clause, no Google Play Services)
- **App Metadata:** `package_info_plus` for the app version, and `device_info_plus` for the OS version and device model in the local diagnostics report
- **Local App Files:** `path_provider` for private app-support diagnostics and retained activity GPX storage
- **Preferences:** `shared_preferences` for non-secret display and language settings
- **Security:** `crypto` for PKCE challenge generation
- **Crash Reporting:** opt-in `sentry` (pure-Dart, Sentry protocol) for remote error reports to Endurain's managed diagnostics endpoint, behind an injectable `CrashReporter` adapter
- **Localization:** Flutter gen-l10n from ARB files with 30 supported locales
- **SQLite:** `sqflite` for on-device metadata storage and `sqflite_common_ffi` for test-only in-process coverage
- **Quality:** `flutter_lints` with strict casts, strict inference, strict raw types, and additional lint rules

## Getting Started

### Prerequisites

- Flutter SDK 3.50.0 or higher
- Dart SDK 3.14.0 or higher
- Xcode (for iOS development)
- Android Studio (for Android development)
- A running Endurain server, v2027.1 or newer

### Installation

1. Clone the repository:
```bash
git clone https://github.com/endurain-project/endurain-flutter.git
cd endurain-flutter
```

2. Install dependencies:
```bash
flutter pub get
```

3. Generate localization files:
```bash
flutter gen-l10n
```

4. Run the app:
```bash
# For iOS
flutter run -d ios

# For Android
flutter run -d android
```

### Android Device Setup

For Android development, install Android Studio and use its SDK Manager to
install the Android SDK, Platform-Tools, Build-Tools, Command-line Tools, and the
required Android platform packages. Then accept SDK licenses:

```bash
flutter doctor --android-licenses
flutter doctor -v
```

To run on a physical Android device, enable Developer options and USB debugging on the device, connect it with a data-capable USB cable, and accept the USB debugging authorization prompt. Verify that Flutter sees the device before running the app:

```bash
flutter devices
flutter run -d <android-device-id>
```

The Android build scripts use Kotlin DSL (`.kts` files). The AGP 9 opt-outs `android.builtInKotlin=false` and `android.newDsl=false` stay in `android/gradle.properties` on purpose: Flutter's Gradle tooling re-adds them on every `flutter build apk`, and Flutter plugins still apply `org.jetbrains.kotlin.android` and the legacy variant API. The Kotlin plugin is therefore applied explicitly (version 2.5.0 in `settings.gradle.kts`). Dependency versions, the Android Gradle plugin and the Kotlin version for both the phone and Wear OS builds are declared once, in the shared version catalog `android/gradle/libs.versions.toml`. Once the Flutter tool stops adding the flags, they can be removed. Current Android builds can still show upstream plugin warnings; if the debug build succeeds, track them with dependency updates rather than editing files in the local pub cache.

### Android Health Sync Availability

Health sync is optional. Android 14 and later include Health Connect as a system component. On earlier Android versions, the user must install the separate Health Connect provider before importing workouts. On devices where the provider is unavailable, the app keeps GPS recording and manual GPX upload available and shows health sync as unavailable.

### Health Platform Permissions

The imports are read-only: they never write to Health. Endurain requests access
in two separate requests: one for workouts, with only what is needed to find
them and convert them to GPX (with a route) or TCX (without one), and one for
daily health data, made only when the user sets that import up. Users grant
access through the platform authorization screen and can revoke it later in Apple Health or
Health Connect settings. On Android, Health Connect's permission rationale screen links to the
[mobile app privacy policy](https://docs.endurain.com/privacy/mobile-app-privacy-policy/).

On iOS, the Runner target requires the HealthKit capability
(`com.apple.developer.healthkit`) with background delivery
(`com.apple.developer.healthkit.background-delivery`, which the App ID's
provisioning profile must include), `NSHealthShareUsageDescription`, and
`NSHealthUpdateUsageDescription` (the iPhone and the Apple Watch app both
request write access, see below). Background delivery lets HealthKit wake the
app when a workout or workout route is saved, and, with the automatic import of
daily health data on, when sleep or a weight is saved, so automatic import runs
without the app being opened. HealthKit may save an outdoor workout's route after the
workout itself, so automatic import leaves a workout without a route that
HealthKit does not mark indoor for one hour after it ends; if no route arrives
by then, a later pass imports it as TCX. To run that pass without the app being
opened, the Runner lists the `fetch` background mode and the
`com.endurain.endurain.health-import` task in `BGTaskSchedulerPermittedIdentifiers`:
a background app refresh is requested for when the hold ends, and iOS decides
when it actually runs. For Health sync, Endurain reads:

- Workouts, to discover activity sessions and their start/end times.
- Workout routes, to build the GPX track of a workout that has one.
- Heart rate, to attach available samples to GPX track points, or to the TCX of a workout without a route.

For the import of daily health data, Endurain reads steps, sleep, weight, body
fat and water, and for each night heart rate, resting heart rate, heart rate
variability, blood oxygen, breathing rate and wrist temperature. The user
chooses which of steps, sleep, weight and water are sent to their server.

Three other features use HealthKit, outside the imports:

- On iOS 26 and newer, the iPhone runs a temporary `HKWorkoutSession` that
  receives live heart rate (for example from AirPods Pro 3) during a recording.
  This needs write access for workouts, but the session is always discarded,
  never saved to Health.
- The Apple Watch app saves each recorded workout to Health with its route,
  distance, heart rate and active energy. It also reads the heart rate,
  distance and active and resting energy its workout screens show.
- "Save to health" saves each recording made on the iPhone to Health with its
  route, distance and heart rate. When access was never asked for, it asks
  after the first recording.

The iPhone and Apple Watch apps share one HealthKit authorization, so every
feature except the import of daily health data makes the same request, for
everything the two apps use:

- Read and write: workouts, workout routes, heart rate, active energy, and
  distance for walking and running, cycling, swimming and downhill snow sports.
  On iOS 18 and watchOS 11 or newer, also distance for rowing, paddle sports,
  cross-country skiing and skating.
- Read only: resting energy.

HealthKit intentionally does not reveal individual read-grant status, so users
manage those choices in the Health app or iOS Settings.

On Android, the manifest declares these Health Connect permissions:

- `READ_EXERCISE`, to discover exercise sessions.
- `READ_DISTANCE`, for the distance of each imported workout.
- `READ_HEART_RATE`, to attach available samples to GPX track points, or to the TCX of a workout without a route.
- `READ_EXERCISE_ROUTES`, to retrieve the GPS route. Health Connect may require
  separate user consent for routes written by another app; until it is granted,
  such a workout is not importable, because its route would be lost for good.
- `READ_STEPS`, `READ_SLEEP`, `READ_WEIGHT`, `READ_BODY_FAT`,
  `READ_BODY_WATER_MASS`, `READ_HYDRATION`, `READ_RESTING_HEART_RATE`,
  `READ_HEART_RATE_VARIABILITY`, `READ_OXYGEN_SATURATION`,
  `READ_RESPIRATORY_RATE` and `READ_SKIN_TEMPERATURE`, for the import of daily
  health data. Endurain requests them together, with `READ_HEART_RATE`, when the
  user sets that import up, whichever kinds are switched on: Health Connect
  stops asking after two refusals.
- `READ_HEALTH_DATA_HISTORY`, to read data from more than 30 days before the
  user first gave Endurain access. Endurain requests it only when the user taps
  "Allow access" on the notice that older data may be missing. Without it,
  Endurain imports what Health Connect still shares.
- `READ_HEALTH_DATA_IN_BACKGROUND`, for automatic import while the app is not
  in the foreground (periodic WorkManager work). Endurain requests it only when
  the user turns automatic import on. Without it, automatic import runs only
  when the app opens.
- `WRITE_EXERCISE`, `WRITE_EXERCISE_ROUTE`, `WRITE_DISTANCE` and
  `WRITE_HEART_RATE`, to save the workouts recorded in Endurain (and on Wear OS)
  with their route, distance and heart rate. Endurain asks for them once, after
  the first recording on the phone or Wear OS, and saves whatever subset the
  user allows.

Endurain does not request `READ_TOTAL_CALORIES_BURNED`: nothing in the app uses
it, and Google Play rejects Health Connect permissions that no feature uses. The `health` package leaves a total
it may not read empty instead of dropping the workout. Add a permission only in
the release whose feature uses it.

After an app update adds a new Health Connect permission, existing users must
open Health sync and authorize access again; Android does not add the new grant
automatically. Health Connect stops showing its permission dialog after two
denials, so the Health access screen then offers a button that opens the Health
Connect permission screen (or the app's system settings if that screen cannot be
opened). The sensor screens likewise offer a button that opens the system
settings when Bluetooth access is blocked.

## SSO/OAuth Callback

The app signs in with SSO using PKCE, and the server sends the browser back to the app at this callback URL (Android and iOS):

```text
com.endurain.endurain:/auth/sso/callback
```

This is the reverse-DNS custom scheme form that RFC 8252 recommends, and it is the default `ALLOWED_REDIRECT_URIS` of an Endurain v2027.1+ server. If your server overrides `ALLOWED_REDIRECT_URIS`, the list must include this exact URL. The app reads the server's allowed list before opening the browser and shows an error instead of starting a sign-in the server would reject.

A successful sign-in returns a `session_id` query parameter, which the app exchanges for tokens with its PKCE verifier:

```text
com.endurain.endurain:/auth/sso/callback?session_id=...
```

A failed sign-in returns an `error` parameter instead (for example `sso_email_unverified`). The app shows a specific message only for the failure codes the server documents and a generic one for anything else. A callback, success or error, that arrives when no single sign-on is in progress is ignored, so another app cannot cancel a sign-in or spend its PKCE verifier on a forged `session_id`.

The old `endurain://auth/sso/callback` address is no longer registered, so links to it do not open the app.

Incoming links are handled by `app_links`, so Flutter's built-in deep linking is turned off (`flutter_deeplinking_enabled` in `AndroidManifest.xml`, `FlutterDeepLinkingEnabled` in `Info.plist`). Leave it off: when it is on, the router also receives the callback, sends it to home, and closes the login screen before the sign-in finishes.

For production deployments that control a public domain, verified HTTPS callbacks are a stronger option. Android App Links and iOS Universal Links let the operating system verify that the domain is allowed to open the Endurain app, which reduces the risk of another app claiming the custom scheme. PKCE already protects the custom-scheme flow, but verified links add an OS-level ownership check. The app does not support an HTTPS callback yet. Adding one needs both app and server/domain configuration:

- Configure the mobile app to accept the HTTPS callback path with Android `android:autoVerify="true"` App Links and iOS Associated Domains.
- Serve Android Digital Asset Links from `https://<your-domain>/.well-known/assetlinks.json`.
- Serve the Apple App Site Association file from `https://<your-domain>/.well-known/apple-app-site-association`.
- Add the HTTPS callback URL to the Endurain server and identity-provider allowed redirect/callback URL configuration.

## Private Certificate Authorities

A server can use a certificate from your own certificate authority instead of a public one. Install the authority's certificate (not the server's) on the phone:

- **Android:** in the system settings, open **Security & privacy > More security & privacy > Encryption & credentials > Install a certificate > CA certificate**. The names vary by device; searching the settings for "CA certificate" also finds it. The app reads the installed authorities when it starts and each time you return to it.
- **iPhone:** install the certificate's profile, then turn on full trust for it under **Settings > General > About > Certificate Trust Settings**.

The app still checks everything else, so the certificate must be valid and name the host in the server URL.

An installed authority can vouch for any server, not only yours. Whoever holds its key, such as an employer that manages the phone, can read the app's traffic if it passes through their network. Install only an authority you trust. After removing one on Android, restart the app so that it stops trusting it.

## Local Diagnostics

The app keeps a local diagnostics report to help investigate field issues when a tethered Flutter or Xcode console is not available. Open **Settings > Diagnostics** after relaunching the app to review recent events, captured Flutter/Dart errors, and the raw privacy-filtered report.

Diagnostics are stored only in the app's private support directory and are never uploaded automatically. The report starts with a header naming the app version, build mode, platform, OS version, and device model. It then keeps up to 150 high-level breadcrumbs: app startup and lifecycle (consecutive changes are folded into one entry), screen changes and router redirects, session changes with their reason, token refreshes that failed, failed HTTP requests, single sign-on steps, errors shown to the user, activity recording start/pause/resume/stop, uploads, health sync, point-count milestones, and catchable Flutter/Dart errors.

The report is built to be safe to share. It never records GPS coordinates, the device's name or identifiers, server addresses, or the message of an error, which can hold text from the server or your data. Hosts and IP addresses in socket errors, email addresses, and the credentials in `Authorization` values (`Bearer`, `Basic`, `Digest`) are scrubbed too. An HTTP request is recorded by endpoint template only (`/api/v1/auth/sessions/:id/tokens`), a route outside the app's own as `unmatched`, and an error by its type, code, HTTP status, the type of its cause, and, when nothing handled it or the recorder failed, its stack trace. Token-like values, home/container paths, and coordinate-looking strings are also scrubbed before saving. The report is written atomically, so closing the app mid-write cannot corrupt it or turn collection off.

Separately, **opt-in remote crash reporting** can forward captured Flutter/Dart errors to Endurain's managed diagnostics service. It is off by default and fully independent of local diagnostics — the user may enable neither, either, or both. Reporting uses the Sentry protocol and always targets the managed Endurain diagnostics endpoint (`diagnostics.endurain.com`); there is no user-configurable DSN. A crash report describes the error as the local report does, by its type, codes, and stack trace and never its message, and nothing is transmitted until the user opts in and the managed endpoint is configured in the build.

iOS `.ips` crash reports remain separate system-generated native crash reports. The local diagnostics report complements them by preserving app-side context from before the crash.

## Manual QA Checklists

### Android: Active Recording - Location Provider Loss

Use these steps to validate provider changes on a physical or emulated Android device, in addition to the native service lifecycle tests.

**Prerequisites:** A running Endurain server, a connected Android device with GPS and network location enabled, and developer options active.

1. Open the app and start an activity recording.
2. Verify the foreground-service notification appears and that the recording status is active.
3. Background the app (press Home or the recents button).
4. Open the device Settings and disable **all** location providers (both GPS and network/Wi-Fi scanning). On most devices this is under *Location > App permissions* or by toggling the master location switch.
5. Wait approximately 5–10 seconds for the service to detect the provider change.
6. Return to the app.

**Expected results:**
- The recording reports a failure and retains the collected points.
- Resume and Stop remain available. Resume cannot start collection while permission or location services are unavailable.
- Reopening restores the same session as paused when collection failed. It does not create a completed history entry or upload the interrupted track.
- Stop opens the existing confirmation dialog, with save and discard choices.

**Recovery path:** Re-enable location providers, then resume the existing recording.

### Active Recording Relaunch

1. Start a recording, collect several fixes, then remove the app from recents.
2. Reopen it. A still-running native recorder must remain recording without a new segment or a reset timer. If collection was terminated, it must restart the same session and create a new segment on the next fix.
3. Repeat with an explicitly paused recording. It must stay paused.
4. Repeat before the first GPS fix. The session must not be discarded.
5. Revoke location permission, reopen, and verify the track is retained without an upload. Restore permission and resume, or explicitly stop and save or discard.
6. Stop and save normally. Verify exactly one local activity with the original session ID and connection ownership, and no duplicated points around reconnection.

On iOS, recording works with While Using location access, including with the screen locked: the recorder holds a background activity session, and the app never asks for Always. If iOS terminates the app during a recording, it relaunches it in the background when location updates are available, and the recorder recreates the session to rejoin it. iOS force-quit suppresses background location relaunch until the user opens the app again. Android force-stop and manufacturer battery restrictions can also stop collection. The app preserves the session and restarts when permitted; it cannot reconstruct missing GPS points. Time spent without collection is excluded on restart, using the last persisted fix as the available checkpoint.

## Development Workflow

Run static analysis:

```bash
flutter analyze
```

Run tests:

```bash
flutter test
```

### What CI verifies (and what it does not)

CI runs a Flutter version pin check (the `Version pins` job), formatting, Dart
analysis, a dead-code check (`dart run tool/check_dead_code.dart`, which fails
when a public declaration in `lib/` is referenced nowhere in `lib/`; justified
exceptions go in `.github/dead-code-allowlist.txt` with a reason), the Dart
test suite with a coverage threshold (80% overall and 60%
per file), the Kotlin unit tests, Android lint (`:app:lintDebug`) for the phone
app, and the minified release APKs, signed with a key made for that run. It also builds, tests and lints the Wear OS app
(a separate Gradle build, see [Wear OS app](#wear-os-app)). The `Integration`
workflow runs the `integration_test/` smoke tests on an Android emulator for
changes to `lib/`, `android/` or `integration_test/`. Two more checks run on
pull requests: `Conventional Commits` validates the PR title and every commit
(see [CONTRIBUTING.md](CONTRIBUTING.md)), and `Contributor License Agreement`
verifies the accepted agreement.

A separate iOS workflow builds the app for the simulator, runs the native
XCTests in `ios/RunnerTests`, the Apple Watch unit tests in
`ios/EndurainWatchTests` (the `EndurainWatch` scheme on a watchOS simulator)
and the integration tests on a macOS runner. macOS runners are the most
expensive, so on pull requests it runs only when a change can break iOS or
watchOS: `ios/**`, `lib/**`, `pubspec.yaml`, `pubspec.lock`, `.flutter-version`,
`test/fixtures/**`, `integration_test/**` or the workflow itself. It also runs
on pushes to `main` and can be started by hand from the Actions tab
(`workflow_dispatch`). It takes about 15 minutes, so for quicker feedback while
changing `ios/**`, build locally first:

```bash
# Compiles the Swift sources, the embedded Apple Watch app and the Xcode
# project configuration. Because of the watch app, a simulator build needs a
# simulator id (see `flutter devices`).
flutter build ios --simulator --debug -d <simulator-id>
```

CI does not sign the app or run it on a device, so check device-only behaviour
(HealthKit, background location, entitlements) on a real iPhone.

Collect coverage and check the minimum line coverage thresholds. The script
applies the exclusion list in `.github/coverage-excludes.txt` (with the reason
for each entry), which CI uses too:

```bash
flutter test --coverage
.github/scripts/check_coverage.sh
```

The Flutter version is pinned in several places (the workflows, the CI builder
image's Dockerfile). `.flutter-version` is the source of truth and CI fails when
a pin drifts from it. After changing the Dockerfile or the Flutter version,
rebuild the CI builder image with the "Build CI builder image" workflow, then
pin the digest it prints in its run summary with
`.github/scripts/pin_ci_image_digest.sh sha256:<digest>`.

Regenerate localization classes after changing ARB files:

```bash
flutter gen-l10n
```

The app ships in 30 languages (listed in `lib/core/localization/app_locales.dart`). The Flutter UI's translations live in `lib/l10n/app_<code>.arb`, with `app_en.arb` as the source; it and `app_pt.arb` carry the `@` metadata, which `l10n.yaml` requires (`required-resource-attributes`). Add every new entry to all 30 files.

Text the operating system shows outside Flutter is translated separately, in the same 30 languages:

- Android phone app (notifications, the Health Connect rationale): `android/app/src/main/res/values-*/strings.xml`. The build generates the Android 13+ per-app language list from these folders (`generateLocaleConfig`).
- Wear OS app: `android/wear/src/main/res/values-*/strings.xml`.
- iPhone app: `ios/Runner/Localizable.xcstrings` (its notification) and `ios/Runner/InfoPlist.xcstrings` (its permission prompts).
- Apple Watch app: `ios/EndurainWatch/Localizable.xcstrings` (its screens) and `ios/EndurainWatch/InfoPlist.xcstrings` (its permission prompts).

The native text follows the device language (or, on Android 13+ and iOS, the per-app language set in system settings); the in-app language picker does not change it.

## Building from Source

### iOS

For a local release build:

```bash
BYPASS_PERMISSION_LOCATION_ALWAYS=1 flutter build ios --release
```

For TestFlight or App Store Connect, install an Apple Distribution certificate
for the configured development team, then build the signed IPA:

```bash
BYPASS_PERMISSION_LOCATION_ALWAYS=1 flutter build ipa --release

# Or with ENDURAIN_CRASH_REPORTING_DSN configuration
BYPASS_PERMISSION_LOCATION_ALWAYS=1 flutter build ipa --release \
  --dart-define=ENDURAIN_CRASH_REPORTING_DSN='https://<key>@diagnostics.endurain.com/<project>'
```

`BYPASS_PERMISSION_LOCATION_ALWAYS=1` makes `geolocator` leave out its request for
Always location. Endurain only asks for When In Use, and without the flag App
Store Connect warns about a missing `NSLocationAlwaysAndWhenInUseUsageDescription`
(ITMS-90683). Run `flutter clean` first if the last build was made without it.

Upload `build/ios/ipa/Endurain.ipa` with Transporter or Xcode Organizer. Before
each upload, increment the Flutter build number in `pubspec.yaml`; App Store
Connect requires a unique, increasing build number.

### Apple Watch app

The iOS app embeds a watchOS companion app (`ios/EndurainWatch`, SwiftUI,
watchOS 10 or newer). It records every activity type the phone does with an
`HKWorkoutSession`, saves each workout and its route to Health, and hands the
finished session to the iPhone over WatchConnectivity. The iPhone keeps it in
a durable inbox (`ios/Runner/Watch`) until Endurain has stored it as a local
activity, which then uploads like any other; only then is the watch told to
delete its copy. Code shared by both apps (the transfer protocol, the handoff
envelope and the file stores) lives in `ios/Shared/Watch`; the logging, the
HealthKit activity mapping and the location-manager configuration both apps use
are in `ios/Shared/Platform`.

- The watch app's bundle identifier is `com.endurain.endurain.watchkitapp`,
  with the HealthKit capability. Register it for the development team before
  the first signed build or upload.
- It takes its version and build number from `pubspec.yaml`, like the iPhone
  app, so `flutter build ipa` ships both together.
- To run it, open `ios/Runner.xcworkspace` in Xcode and run the
  `EndurainWatch` scheme on a paired watch or a watchOS simulator paired with
  an iPhone simulator.
- Workouts without a GPS route (no fix, or location turned off during the
  workout) are uploaded by the phone as TCX files with the watch's heart rate
  and distance. The watch keeps every workout until the phone confirms it, and sends a
  delivered workout again if the phone has not confirmed it, the next time
  the watch syncs (the phone ignores duplicates). The first resend waits 10
  minutes and each later one twice as long, up to 24 hours. A workout the phone
  never confirms stays on the watch until you delete it from the list behind
  "Waiting for Endurain on your iPhone" on the start screen, as on Wear OS.
- Health Sync skips every workout the watch app saved to Health, so a watch
  workout is never imported twice.

### Android

Debug builds do not require release signing credentials:

```bash
flutter build apk --debug
```

Release builds require Android signing configuration. Copy
`android/key.properties.example` to ignored `android/key.properties` and fill it locally, or provide the documented `ANDROID_KEYSTORE_*` environment variables in CI. A release build now fails rather than falling back to the debug key when any signing input is missing.

GitHub Actions release builds require these repository secrets:

- `ANDROID_KEYSTORE_BASE64`: base64-encoded upload keystore.
- `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS`, and `ANDROID_KEY_PASSWORD`: upload-key credentials.
- `ANDROID_UPLOAD_CERT_SHA256`: expected SHA-256 certificate fingerprint, with or without colon separators.

For a published release, tag the commit as `vX.Y.Z+BUILD` mirroring pubspec's `version:` field (for example `v0.8.0+11`). CI splits the tag into the Android `versionName` (`0.8.0`) and `versionCode` (`11`), and fails the build if the tag does not match `pubspec.yaml`. Because Google Play requires a strictly increasing `versionCode`, bump the build number in `pubspec.yaml` before tagging. Manual workflow runs instead require an explicit semantic `version_name` and positive, monotonically increasing `version_code`.

Release builds may also bake in the managed diagnostics DSN for opt-in remote crash reporting. Set the optional GitHub repository **variable** `ENDURAIN_CRASH_REPORTING_DSN` (a Sentry/GlitchTip DSN — a public, send-only client identifier, so it is a variable rather than a secret). CI passes it to the build as `--dart-define=ENDURAIN_CRASH_REPORTING_DSN=...`. It is intentionally not hardcoded in source, so builds from source (forks, F-Droid) omit it and never point crash reports at the Endurain-operated endpoint by default. Remote crash reporting always targets this managed endpoint when the user opts in — there is no user-configurable DSN. When the variable is unset, the build simply ships no managed default and opt-in remote crash reporting stays inactive. For local runs or local/iOS release builds, pass the same flag to `flutter run` or `flutter build`:

```bash
# Run a release build on a connected device with the DSN baked in
flutter run -d <device-id> --release \
  --dart-define=ENDURAIN_CRASH_REPORTING_DSN='https://<key>@diagnostics.endurain.com/<project>'

# Or build a release artifact
flutter build apk --release \
  --dart-define=ENDURAIN_CRASH_REPORTING_DSN='https://<key>@diagnostics.endurain.com/<project>'
```

To avoid repeating long values (and to keep them out of shell history), put your `--dart-define` values in a git-ignored JSON file (`dart-defines.json` is in `.gitignore`) and pass `--dart-define-from-file=dart-defines.json` instead:

```jsonc
// dart-defines.json (git-ignored)
{
  "ENDURAIN_CRASH_REPORTING_DSN": "https://<key>@diagnostics.endurain.com/<project>"
}
```

```bash
flutter build apk --release --dart-define-from-file=dart-defines.json
# or for App Bundle
flutter build appbundle --release --dart-define-from-file=dart-defines.json
```

`flutter build appbundle` builds the phone app only. A Google Play release
also needs the Wear OS app's bundle; see
[Publishing to Google Play](#publishing-to-google-play).

### Wear OS app

The Wear OS app (`android/wear`, Kotlin, Compose for Wear OS, Wear OS 3 or
newer) records every activity type the phone does with Health Services
(GPS, heart rate, distance, calories) and hands each finished session to the
phone over the Wearable Data Layer. The phone app keeps it in a durable inbox
until Endurain has stored it as a local activity, which then uploads like
any other; only then does the watch delete its copy. Code shared by both
apps (the protocol, the handoff envelope and the file stores) lives in
`android/watch_shared/common`, which both Gradle builds compile. Code only the
watch uses (the recording model and the handoff builder) is in
`android/watch_shared/watch`, which only the Wear OS build compiles.

A "Start workout" tile opens the app. While a workout runs, its ongoing
activity shows the elapsed time and whether it is paused. Starting a workout
while another app is recording one asks for confirmation first, because Health
Services ends the other app's exercise. A type the watch's Health Services
does not support is still listed; starting it shows a message instead.

It is a standalone Gradle build, so `flutter build apk` never compiles it.
Build it with the phone build's Gradle wrapper (generated by any Flutter
Android build, for example `flutter build apk --config-only`):

```bash
cd android
./gradlew -p wear assembleDebug        # build/outputs/apk/debug in android/wear
./gradlew -p wear testDebugUnitTest lintDebug
```

- It has the same application id as the phone app
  (`com.endurain.endurain`), which the Data Layer requires, and must be
  signed with the same key; release builds read the same `key.properties`
  or `ANDROID_KEYSTORE_*` variables. Upload its release build to a Wear OS
  track of the same Play listing; Play rejects a watch bundle on a phone
  track.
- Its version name follows `pubspec.yaml`; its version code is the Flutter
  build number plus 1,000,000, because Play requires a distinct version code
  for each APK in a release. `-Pendurain.buildName=<name>` and
  `-Pendurain.buildNumber=<number>` override both, like `flutter build`'s
  `--build-name` and `--build-number`.
- The **Build Android** workflow builds it after the phone APK, with the same
  version and upload key, checks both signatures, and attaches it to the
  release as `wear-release.apk`. Install it on a watch with
  `adb -s <watch> install wear-release.apk`, and install the phone app from
  the same release (`app-release.apk`). A phone app from Google Play is
  signed with Google's app-signing key instead of the upload key, so a
  watch app from GitHub cannot connect to it. Install both apps from GitHub,
  or both from Play.
- Workouts without a GPS route are uploaded by the phone as TCX files with the
  watch's heart rate and distance. A workout the phone never confirms stays on
  the watch until you delete it from the list behind "Waiting for Endurain on
  your phone" on the start screen.
- Because it is its own Gradle root (`android/wear`), it does not read
  `android/local.properties` or Flutter's JDK setting. If Gradle cannot find
  the Android SDK or a JDK 17, set `ANDROID_HOME` (the `sdk.dir` from
  `android/local.properties`) and `JAVA_HOME`, or add an
  `android/wear/local.properties` with `sdk.dir`.

#### Publishing to Google Play

Google Play takes one bundle per form factor under the same listing. Build
both with the same version (the tag's, or `pubspec.yaml`'s) and the upload
key:

```bash
# Phone app → build/app/outputs/bundle/release/app-release.aab
flutter build appbundle --release \
  --split-debug-info=build/debug-info \
  --dart-define=ENDURAIN_CRASH_REPORTING_DSN='https://<key>@diagnostics.endurain.com/<project>'

# Wear OS app → android/wear/build/outputs/bundle/release/endurain-wear-release.aab
cd android
./gradlew -p wear bundleRelease \
  -Pendurain.buildName=<version name> -Pendurain.buildNumber=<build number>
```

The `--dart-define` only applies to the Flutter phone app; the watch app is
native Kotlin and has no crash-reporting DSN.

Keep `build/debug-info` from each release build: its crash reports can only be
symbolicated with that build's symbols (`flutter symbolize`). The **Build
Android** workflow attaches them to the GitHub release as
`app-release-debug-info.zip`.

#### Builds without the Wear OS link

The Wearable Data Layer comes from Google Play Services
(`play-services-wearable`). The phone app includes it by default; a Gradle
property leaves it out, and the watch link then reports "unsupported" while
the rest of the app is unchanged:

```bash
flutter build apk --release --android-project-arg=endurain.wearable=false
```

Leaving the link out also leaves out every other Google Play Services
library, so that build is free of Google Play Services: `geolocator_android`,
which would bring `play-services-location`, then reads the map's position from
Android's `LocationManager` instead of the fused location provider. CI checks
that this build depends on no Google Play Services library.

Releases ship both phone APKs, arm64 only (`--target-platform android-arm64`),
with the same version and upload key: `app-release.apk` with the Wear OS link,
and `app-release-no-play-services.apk` without it, for phones without Google
Play Services. Both come from the same Dart code, so
`app-release-debug-info.zip` symbolicates either.

## Project Structure

```
lib/
├── main.dart                 # App entry point
├── app.dart                  # Root app widget
├── app/                      # Composition root: AppServices, modules, navigation (go_router), shell widgets
├── core/
│   ├── auth/                 # Auth, SSO, session store, and secure storage
│   ├── config/               # App configuration and environment helpers
│   ├── constants/            # App-wide constants (API, UI, map)
│   ├── diagnostics/          # Local diagnostics and opt-in crash reporting
│   ├── localization/         # Supported locales and localization delegates
│   ├── location/             # Location service and settings
│   ├── models/               # Shared app models and exception types
│   ├── network/              # API client, HTTP policies, and connectivity
│   ├── services/             # Preferences store, map tile-source settings, and platform wrappers (platform/)
│   ├── theme/                # Theme configuration and tokens
│   └── utils/                # Validators, dialogs, error localization, platform helpers
├── features/                 # Each feature: controllers, models, repositories, screens, services, widgets (as needed)
│   ├── account_migration/    # Adoption of connection profiles from earlier app versions
│   ├── activity/             # Recording, local storage, upload queue, history and details
│   ├── auth/                 # Login, MFA, SSO, and session controllers
│   ├── health/               # HealthKit/Health Connect import, sync, and access screens
│   ├── health_records/       # Health tab: the server's health data, logging, targets and sources
│   ├── map/                  # Map screen, tile-server settings, and location state
│   ├── sensors/              # Bluetooth heart-rate, power, and cadence/speed sensors
│   ├── settings/             # Settings and server configuration screens
│   └── watch/                # Apple Watch and Wear OS handoff inbox
├── shared/
│   ├── adaptive/             # Material/Cupertino adaptive components
│   ├── layout/               # Large-screen and readable-width layout helpers
│   ├── map/                  # Shared map tile layer with the source attribution
│   └── state/                # SafeNotifier and controller ownership helpers
└── l10n/                     # ARB files and generated localizations
test/
├── app/                      # Composition root, modules, and navigation tests
├── architecture/             # Architecture guard tests (layering, boundaries, feature coupling, file size)
├── core/                     # Unit tests for services, models, and utilities
├── features/                 # Feature unit and widget tests
├── fixtures/                 # Shared JSON test vectors (also run by the Kotlin and Swift tests)
├── helpers/                  # Test fakes and widget harnesses
├── l10n/                     # Localization and resource tests
├── shared/                   # Adaptive, layout, and state tests
└── tool/                     # Tooling tests, including coverage checker tests
integration_test/             # On-device smoke tests
tool/                         # Coverage threshold and dead-code utilities
android/
├── app/                      # Phone app: native recorder, foreground service, Kotlin unit tests
├── wear/                     # Wear OS app (separate Gradle build)
├── watch_shared/
│   ├── common/               # Kotlin shared by the phone and Wear OS apps
│   └── watch/                # Kotlin used only by the Wear OS app
└── gradle/libs.versions.toml # Version catalog: Android/Wear dependency, AGP and Kotlin versions
ios/
├── Runner/                   # iPhone app: native recorder, HealthKit, watch inbox
├── RunnerTests/              # XCTests for the iPhone app and the shared Swift code
├── EndurainWatch/            # Apple Watch app
├── EndurainWatchTests/       # Apple Watch unit tests (EndurainWatch scheme)
└── Shared/                   # Swift code shared by the iPhone and Apple Watch apps (Watch/, Platform/)
docker/
└── flutter-build/            # Dockerfile of the CI builder image
.github/                      # Workflows, composite actions, CI scripts, dead-code allowlist
```

## Local Activity Storage Design

Activities are recorded and saved on-device for upload to the server. Metadata is stored in SQLite (via `SqfliteActivityStore`), while GPX and TCX files remain on disk.

### Current layout (SQLite metadata + activity files)

Completed recordings are stored under the app's private support directory:

```
<app-support>/
├── activity_records/
│   ├── active/                    # Active-session log owned by the native recorder
│   └── gpx/
│       └── <activity-id>.gpx      # Raw GPX 1.1 file for each recording (<activity-id>.tcx for a workout without GPS)
└── endurain_private/
    └── databases/                 # activity.db, health_import.db and health_save.db
```

Activity metadata lives in a SQLite database (`activity.db`, schema v17) under `<app-support>/endurain_private/databases/`. The database holds three tables:

| Table                  | Purpose                                                  |
|------------------------|----------------------------------------------------------|
| `schema_version`       | Single-row version counter used to gate migrations.      |
| `local_activity`       | One row per activity, all metadata columns.              |
| `activity_laps`        | The manual laps of a recording, one row per lap.         |

Each `local_activity` row contains: `id`, `activity_type`, `started_at`, `ended_at`, `elapsed_duration_seconds`, `moving_duration_seconds`, `distance_meters`, `average_speed_meters_per_second`, `max_speed_meters_per_second`, `elevation_gain_meters`, `average_heart_rate_bpm`, `average_power_watts`, `average_cadence_rpm`, `point_count`, `gpx_file_name` (a GPX or TCX file name), `upload_status`, `idempotency_key`, `connection_origin`, `connection_profile_id`, `origin_app` and `origin_name` (the app that recorded an imported workout, null for Endurain's own recordings), `auto_retry_eligible`, `gpx_cleanup_pending`, `created_at`, `updated_at`, `uploaded_at`, `last_upload_attempt_at`, `last_upload_error_code`, `attempt_count`, `next_attempt_at` (the persisted retry state of the upload queue), `pending_type_activity_id` (the server activity of an uploaded TCX walk or hike whose type is still to be set), and `pauses` (a JSON list of when the recording was paused, null when that is not known). Each `activity_laps` row holds `record_id`, `lap_index`, `started_at`, `duration_seconds` and `distance_meters`; a recording without a Lap press has none. A recording with laps is stored as GPX and uploaded as a TCX built from it with one lap per row; a watch workout without a route is stored as a TCX that already holds one lap per row and is uploaded as it is. GPX and TCX files live on disk under `gpx/` — only the metadata is stored in the database. Health-imported activities are additionally tracked for provenance and de-duplication in a separate `health_import.db` (schema v5), which also lists the daily health data sent to the server: one `health_metric_days` row per kind, day and app. Recordings waiting to be saved to Apple Health or Health Connect are listed in `health_save.db` (schema v1): one `pending_saves` row (`activity_id`, `attempt_count`, `next_attempt_at`, `created_at`) per recording, deleted once it is saved or dropped.

### Active Recording Recovery Contract

The native recorder owns collection and the private active-session log. Flutter recovery attaches without pausing a live recorder. A stopped recorder restarts only sessions marked `recording`; explicitly paused and failed sessions stay paused until user action. A recording that fails, or that a restart cannot resume, while the app is not on screen posts a "Recording interrupted" notification, removed once the recording runs again, is finished or is discarded. Only a session marked completed or stopping by an explicit Stop is finalized on recovery, preserving interrupted save/upload retries.

Point events carry the local session ID and an offset into the valid persisted-point log. Flutter subscribes before recovery, buffers events during the initial drain, skips replayed offsets, and drains a missing range before accepting later batches. Events from another session are ignored. A sensor the native recorder reads itself (the BLE sensors on Android, HealthKit heart rate on iOS) also reports each reading as it arrives, for live display only: the recording takes its values from the points and the iOS sensor log. Flutter reads the log in pages (`drain` with a `limit`) and keeps only a summary of the track (stats, route, first and last point), so memory grows only by the route's coordinates; both native logs index the file so a page is read without parsing what precedes it. While Flutter runs it also sends the formatted distance and pace or speed for the Live Activity and the Android notification. When its engine ends on Android, for example because the app was swiped away, the recorder counts the stored points itself and goes on with the units and labels Flutter last sent, until Flutter is back. The iPhone does the same for the Live Activity after iOS relaunched the app in the background, with the units and labels the activity still holds. The channel payload version (`payloadVersion` in `native_activity_recorder_channel.dart`) ships together on Dart, Android, and iOS. The session (schema 4) lists the Lap presses as `laps`, each with its time and the moving seconds then, so a recovered recording keeps its laps.

On iOS, Dart-owned BLE readings are durably appended to `sensors.jsonl` in the same private active-session directory before being exposed as live values. The log is scoped to the recording ID, restored before rebuilding GPS points, and removed with the recording. Pause, stop, and discard wait for accepted sensor writes; write or read failures retain a recoverable error state instead of reporting success. This preserves readings captured before process termination, but cannot reconstruct measurements never delivered while the app was terminated. Older recordings without a sensor log remain recoverable.

Native tests exercise timing and collection independently of a real GPS receiver. Android uses test-only Robolectric with resources enabled; host-test packaging explicitly depends on Flutter asset generation for the same variant. Run `cd android && ./gradlew :app:testDebugUnitTest` and the iOS `RunnerTests` scheme in addition to `flutter test`.

### Schema migrations

Schema changes are applied through an ordered, append-only migration map keyed by target version. Fresh installs (`onCreate`) and upgrades (`onUpgrade`) run the same migration steps, so the schema is produced by exactly one code path. To evolve the schema, append a new migration and bump the schema version — shipped migrations are never edited.

### SQLite package decision

**Chosen: `sqflite` (with `sqflite_common_ffi` for tests only)**

| Package               | License    | Reason                                         |
|-----------------------|------------|------------------------------------------------|
| `sqflite`             | Apache 2.0 | De facto Flutter SQLite; Android/iOS native    |
| `sqflite_common_ffi`  | MIT        | In-process SQLite for unit tests (dev only)    |

`sqflite` provides the shipped Android/iOS implementation, while `sqflite_common_ffi` is a `dev_dependency` that runs the same API in-process during unit tests without platform-channel mocks.

`drift` (an ORM built on SQLite) was considered but rejected — the direct SQL API of `sqflite` is sufficient for the current schema and avoids an additional code-generation dependency.

## Contributing

Contributions are welcomed! This mobile app is part of the main Endurain project. Please:

1. Check the [Contributing Guidelines](CONTRIBUTING.md)
2. Open an issue to discuss changes before submitting a PR
3. Accept the [Contributor License Agreement](CONTRIBUTOR_LICENSE_AGREEMENT.md) in the pull request checklist before the PR can be merged
4. Follow the existing code style and architecture patterns
5. Test on multiple platforms when possible

### Development Guidelines

- **Never hardcode strings** - use `AppLocalizations` (l10n)
- **Use constants** - avoid magic numbers, use files in `core/constants/`
- **Platform-adaptive UI** - use `PlatformUtils` for platform checks
- **Open-source first** - prefer well-maintained open-source dependencies when they meet the need; proprietary or store-specific SDKs are acceptable when their product or platform benefit is clear
- **Follow conventions** - see [AGENTS.md](AGENTS.md) and the skills under `.agents/skills/`

## License

This project is licensed under the GNU Affero General Public License v3.0
(AGPL-3.0-only). See [LICENSE](LICENSE) for the full terms. AGPLv3 is a strong
copyleft license: anyone distributing modified versions, or operating modified
network-server software, must make the corresponding source available under
AGPLv3 terms. The mobile app itself is distributed software; the related
Endurain server has its own licensing and source-availability obligations.

Accepted external contributions are also subject to the
[Contributor License Agreement](CONTRIBUTOR_LICENSE_AGREEMENT.md), which gives
the Project Owner the additional right to relicense those contributions in
future releases. The Project Owner will preserve the rights already granted to
the public for releases made under AGPLv3.

## Trademark Notice

Endurain® is a trademark of João Vitória Silva.  

You are welcome to self-host Endurain and use the name and logo, including for personal, educational, research, or community (non-commercial) use.  
Commercial use of the Endurain name or logos (such as offering paid hosting, products, or services) is **not permitted without prior written permission**.

See [`TRADEMARK.md`](TRADEMARK.md) for full details.

---

<div align="center">
  <sub>Built with ❤️ from Portugal | Part of the <a href="https://github.com/endurain-project">Endurain</a> ecosystem</sub>
</div>