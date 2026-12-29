# Security Policy

## Local Data Storage

Activity tracks recorded by the app are stored as GPX files in app-private
storage on the device (Android: `filesDir`, iOS: the app's Application
Support directory). These files are not readable by other apps without root
access or a backup extraction, but they are **not separately encrypted at rest**
beyond any full-disk encryption the OS or device provides.

**Practical expectations:**
- A device with full-disk encryption (enabled by default on modern Android and
  iOS) protects the files while the device is locked.
- Disabling device encryption may expose local track data. The Android app
  turns off backup (`allowBackup="false"`). The activity files, the activity
  and health databases, and the secure-storage preferences are also excluded
  from device-to-device transfer, which some Android 12+ devices still run for
  such an app. The activity storage directories are excluded from iOS backups,
  so a backup should not contain them.
- The Wear OS app leaves all its data out of backups and device-to-device
  transfer. The Apple Watch app leaves out its recordings, the workouts waiting
  for the iPhone and the last workout its widgets show. Its settings, which
  include the server address and the account ID, can be in a backup.
- No auth tokens or credentials are stored alongside the GPX files; those are
  kept separately in the platform keychain/secure storage.

**Network and diagnostics:**
- Self-hosted servers may be reached over plain `http://`. The app allows it,
  warns in the login flow, and shows a "Not secure (HTTP)" indicator.
- The app trusts the certificate authorities you install on the device as well
  as the public ones, so that a server can use a certificate from your own
  authority. Whoever controls an authority installed there can read and change
  the app's traffic, including your sign-in. Install only authorities you
  trust, and remove those you no longer need; on Android, restart the app after
  you remove one. See
  [Private Certificate Authorities](README.md#private-certificate-authorities).
- Remote crash reporting is opt-in and off by default; local diagnostics are
  never uploaded automatically.

If you require stronger at-rest protection for recorded tracks, export and
delete them from the device promptly after each session.

## Reporting a Vulnerability

If you discover a security vulnerability, please follow these steps:

1. **Do not** open a public issue;
2. Send an email to joao@endurain.com with the details of the vulnerability;
3. Include the following in your report:
- Steps to reproduce the vulnerability;
- Potential impact;
- Any suggested fixes, if available.
4. I will provide an acknowledgment when possible.

Please include as much information as possible to help me resolve the issue promptly.

Thank you for helping keep this project secure!
