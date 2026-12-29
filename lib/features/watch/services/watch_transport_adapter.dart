import 'package:endurain/features/watch/models/watch_link_status.dart';
import 'package:endurain/features/watch/models/watch_session_handoff.dart';
import 'package:endurain/features/watch/models/watch_settings.dart';
import 'package:endurain/features/watch/models/watch_transport_event.dart';

/// Injectable seam between the phone and a paired companion watch.
///
/// ## Contract
/// - Implementations MUST NOT throw for an unsupported or unavailable
///   platform: return [WatchLinkStatus.unsupported] and no handoffs
///   instead, so callers never need a platform check.
/// - [readHandoff] is a *read*: the native side keeps a handoff queued
///   until [acknowledgeHandoff] confirms the phone persisted it. This makes the
///   transfer resumable — a crash between read and persist re-delivers the
///   session rather than losing it.
/// - Implementations MUST NEVER log coordinates or device identifiers.
abstract class WatchTransportAdapter {
  /// Push notifications from the native transport (link changes, pending
  /// handoffs). A broadcast stream; late subscribers do not replay history.
  Stream<WatchTransportEvent> get events;

  /// The files of the sessions the watch has handed over and the phone has not
  /// yet acknowledged, oldest first. A long workout takes tens of MB in memory,
  /// so callers [readHandoff] them one at a time.
  Future<List<String>> pendingHandoffs();

  /// The session in the file at [path], one of [pendingHandoffs], or `null`
  /// when this app version cannot read it: such a file stays queued for a
  /// later one. Throws when the file itself cannot be read.
  Future<WatchSessionHandoff?> readHandoff(String path);

  /// Confirms that [sessionId] is durably stored on the phone, allowing the
  /// native side (and in turn the watch) to drop its copy.
  Future<void> acknowledgeHandoff(String sessionId);

  /// Drops every session waiting on the phone, those it cannot read included,
  /// and lets the watch drop its copies.
  Future<void> discardHandoffs();

  /// Sends [settings] to the paired watch, which keeps the latest and applies
  /// them to the next workout it records.
  Future<void> publishSettings(WatchSettings settings);

  Future<void> dispose();
}

/// [WatchTransportAdapter] for platforms with no companion-watch support
/// (desktop, web, the test host runtime) and for builds whose native transport
/// is not present.
class UnsupportedWatchTransport implements WatchTransportAdapter {
  const UnsupportedWatchTransport();

  @override
  Stream<WatchTransportEvent> get events => const Stream.empty();

  @override
  Future<List<String>> pendingHandoffs() async => const [];

  @override
  Future<WatchSessionHandoff?> readHandoff(String path) async => null;

  @override
  Future<void> acknowledgeHandoff(String sessionId) async {}

  @override
  Future<void> discardHandoffs() async {}

  @override
  Future<void> publishSettings(WatchSettings settings) async {}

  @override
  Future<void> dispose() async {}
}
