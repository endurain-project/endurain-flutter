import 'package:endurain/features/activity/services/start_countdown_platform_adapter.dart';

/// [StartCountdownPlatformAdapter] that records its calls and, with
/// [failure], fails every one of them.
class FakeStartCountdownPlatform implements StartCountdownPlatformAdapter {
  FakeStartCountdownPlatform({this.failure});

  final Exception? failure;

  int notificationRequests = 0;
  final List<String> cues = [];
  int warmUpsStarted = 0;
  final List<int> warmUpCountdownSeconds = [];
  int warmUpsEnded = 0;

  /// Runs while the notification permission is being asked for.
  void Function()? onNotificationRequest;

  /// Runs while the warm-up begins.
  void Function()? onWarmUp;

  void _failIfConfigured() {
    final failure = this.failure;
    if (failure != null) throw failure;
  }

  @override
  Future<void> speakCue(
    String text, {
    required bool duckOtherAudio,
    required String languageTag,
  }) async {
    cues.add(text);
    _failIfConfigured();
  }

  @override
  Future<void> beginWarmUp({required int countdownSeconds}) async {
    warmUpsStarted++;
    warmUpCountdownSeconds.add(countdownSeconds);
    onWarmUp?.call();
    _failIfConfigured();
  }

  @override
  Future<void> endWarmUp() async {
    warmUpsEnded++;
    _failIfConfigured();
  }

  @override
  Future<bool> requestNotificationPermission() async {
    notificationRequests++;
    onNotificationRequest?.call();
    _failIfConfigured();
    return true;
  }
}
