import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/core/models/calendar_day.dart';
import 'package:endurain/features/health/models/health_metric_entry.dart';
import 'package:endurain/features/health/models/health_metric_kind.dart';
import 'package:endurain/features/health/models/health_metric_record.dart';
import 'package:endurain/features/health/repositories/health_metric_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fakes/fake_health_metric_store.dart';

void main() {
  final day = CalendarDay(2026, 12, 28);

  HealthMetricRecord steps(int count, {String app = 'com.example.app'}) =>
      HealthMetricRecord(
        kind: HealthMetricKind.steps,
        day: day,
        originApp: app,
        originName: null,
        value: count.toDouble(),
        payload: {'date': '$day', 'steps': count},
      );

  late FakeHealthMetricStore store;
  late HealthMetricRepository repository;

  setUp(() {
    store = FakeHealthMetricStore();
    repository = HealthMetricRepository(store: store);
  });

  Future<List<HealthMetricRecord>> notSent(List<HealthMetricRecord> records) =>
      repository.notSent('profile', records, first: day, last: day);

  test('tells the new and the changed records from those sent', () async {
    final updatedAt = DateTime.utc(2026, 12, 28);
    store.known = [
      HealthMetricEntry.of(steps(1), updatedAt: updatedAt),
      HealthMetricEntry.of(
        steps(2, app: 'com.example.refused'),
        updatedAt: updatedAt,
        error: AppErrorCode.healthDataRefused,
      ),
    ];
    final changed = steps(3);
    final fresh = steps(1, app: 'com.example.other');

    expect(
      await notSent([steps(1), steps(2, app: 'com.example.refused')]),
      isEmpty,
    );
    expect(await notSent([changed, fresh]), [changed, fresh]);
  });

  test('storage failures become a health import failure', () async {
    store.error = StateError('disk');
    await expectLater(
      notSent([steps(1)]),
      throwsA(
        isA<AppException>().having(
          (error) => error.code,
          'code',
          AppErrorCode.healthImportFailed,
        ),
      ),
    );
  });

  test('a database of a newer app keeps its own message', () async {
    store.error = const AppException(AppErrorCode.localDataFromNewerAppVersion);
    await expectLater(
      notSent([steps(1)]),
      throwsA(
        isA<AppException>().having(
          (error) => error.code,
          'code',
          AppErrorCode.localDataFromNewerAppVersion,
        ),
      ),
    );
  });
}
