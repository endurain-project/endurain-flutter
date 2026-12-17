import 'package:endurain/features/activity/models/activity_recording_state.dart';
import 'package:endurain/features/activity/models/activity_type.dart';
import 'package:endurain/features/activity/models/split_interval.dart';
import 'package:endurain/features/activity/services/split_tracker.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('SplitTracker by distance', () {
    SplitTracker tracker() => SplitTracker(const SplitInterval());

    test('shows the time so far in the first split, none completed', () {
      final progress = (tracker()..update(distanceMeters: 0, seconds: 0))
          .update(distanceMeters: 400, seconds: 120);

      expect(progress.unit, SplitIntervalUnit.distance);
      expect(progress.current, 120);
      expect(progress.last, isNull);
    });

    test('closes a split at the interpolated time of the boundary', () {
      final t = tracker()..update(distanceMeters: 0, seconds: 0);
      t.update(distanceMeters: 900, seconds: 300);

      final progress = t.update(distanceMeters: 1100, seconds: 360);

      // The 1000 m boundary lies halfway between the samples: 330 s.
      expect(progress.last, closeTo(330, 1e-9));
      expect(progress.current, closeTo(30, 1e-9));
    });

    test('the next split is measured from the previous boundary', () {
      final t = tracker()..update(distanceMeters: 0, seconds: 0);
      t.update(distanceMeters: 1100, seconds: 330);

      final progress = t.update(distanceMeters: 2100, seconds: 630);

      // First boundary at 300 s, second at 330 + 0.1 * 300 = 600 s.
      expect(progress.last, closeTo(300, 1e-9));
      expect(progress.current, closeTo(30, 1e-9));
    });

    test('a distance that moves backwards is held', () {
      final t = tracker()..update(distanceMeters: 0, seconds: 0);
      t.update(distanceMeters: 800, seconds: 240);

      final progress = t.update(distanceMeters: 790, seconds: 250);

      expect(progress.current, 250);
      expect(progress.last, isNull);
    });

    test('a gap that skips a boundary leaves no last split', () {
      final t = tracker()..update(distanceMeters: 0, seconds: 0);

      final progress = t.update(distanceMeters: 2500, seconds: 750);

      expect(progress.last, isNull);
      expect(progress.current, closeTo(750 - 600, 1e-9));
    });

    test('picked up past the first split, the current split is unknown', () {
      final progress = tracker().update(distanceMeters: 3200, seconds: 900);

      expect(progress.current, isNull);
      expect(progress.last, isNull);
    });

    test('picked up past the first split, the next boundary is reported', () {
      final t = tracker()..update(distanceMeters: 3200, seconds: 900);

      final progress = t.update(distanceMeters: 4200, seconds: 1200);

      expect(progress.last, isNull);
      expect(progress.current, closeTo(60, 1e-9));
    });
  });

  group('SplitTracker by time', () {
    SplitTracker tracker() => SplitTracker(
      const SplitInterval(unit: SplitIntervalUnit.time, timeSeconds: 300),
    );

    test('holds the distance covered in the split', () {
      final t = tracker()..update(distanceMeters: 0, seconds: 0);

      final first = t.update(distanceMeters: 500, seconds: 250);
      expect(first.unit, SplitIntervalUnit.time);
      expect(first.current, 500);
      expect(first.last, isNull);

      final second = t.update(distanceMeters: 700, seconds: 350);
      // The 300 s boundary is halfway: 600 m covered by then.
      expect(second.last, closeTo(600, 1e-9));
      expect(second.current, closeTo(100, 1e-9));
    });
  });

  group('RecordingSplitsTracker', () {
    const interval = SplitInterval();

    ActivityRecordingState active({
      ActivityType type = ActivityType.run,
      int seconds = 0,
    }) => ActivityRecordingState(
      status: ActivityRecordingStatus.recording,
      activityType: type,
      elapsedDurationSeconds: seconds,
    );

    test('gives nothing while no recording is active', () {
      final tracker = RecordingSplitsTracker();

      expect(tracker.update(ActivityRecordingState(), interval), isNull);
    });

    test('follows an active recording and forgets it when it ends', () {
      final tracker = RecordingSplitsTracker();

      expect(tracker.update(active(seconds: 10), interval)?.current, 10);
      expect(tracker.update(active(seconds: 20), interval)?.current, 20);

      expect(tracker.update(ActivityRecordingState(), interval), isNull);
      expect(tracker.update(active(seconds: 5), interval)?.current, 5);
    });

    test('starts over when the split length changes', () {
      final tracker = RecordingSplitsTracker();
      tracker.update(active(seconds: 10), interval);

      final progress = tracker.update(
        active(seconds: 40),
        const SplitInterval(distanceMeters: 500),
      );

      // Seeded afresh at 40 s with nothing covered: the split holds all of it.
      expect(progress?.current, 40);
    });
  });
}
