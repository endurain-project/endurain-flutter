import 'dart:math' as math;

/// Backoff between a durable queue's own retries of one item (an activity
/// upload, a health save).
///
/// It spaces out the attempts across queue drains, so an item that keeps
/// failing is not retried on every app resume or connectivity change. The
/// wait doubles from [initialDelay] up to [maxDelay], with up to [jitter] of
/// it added so many devices do not retry in step.
class RetryBackoff {
  const RetryBackoff({
    this.initialDelay = const Duration(minutes: 1),
    this.maxDelay = const Duration(hours: 6),
    this.jitter = 0.2,
    double Function()? random,
  }) : _random = random;

  final Duration initialDelay;
  final Duration maxDelay;

  /// Fraction of the delay added at random, in `[0, 1]`.
  final double jitter;

  final double Function()? _random;

  static final math.Random _defaultRandom = math.Random();

  /// The wait after the [failureCount]-th consecutive failure (1-based).
  Duration delayAfter(int failureCount) {
    final exponent = (failureCount - 1).clamp(0, 30);
    final base = initialDelay.inMilliseconds * (1 << exponent);
    final capped = math.min(base, maxDelay.inMilliseconds);
    final fraction = (_random ?? _defaultRandom.nextDouble)();
    final withJitter = capped * (1 + jitter * fraction);
    return Duration(
      milliseconds: math.min(withJitter.round(), maxDelay.inMilliseconds),
    );
  }
}
