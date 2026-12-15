import 'package:endurain/core/utils/tcx_document_builder.dart';
import 'package:endurain/features/health/models/health_route_point.dart';
import 'package:endurain/features/health/models/health_workout.dart';
import 'package:endurain/features/health/models/health_workout_type.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('HealthWorkout', () {
    final start = DateTime.utc(2025, 6, 1, 9, 0);
    final end = DateTime.utc(2025, 6, 1, 10, 0);

    test('constructs with route — hasRoute is true', () {
      final workout = HealthWorkout(
        sourceId: 'uuid-1',
        type: HealthWorkoutType.run,
        startedAt: start,
        endedAt: end,
        route: [
          HealthRoutePoint(
            latitude: 38.0,
            longitude: -9.0,
            time: DateTime.utc(2025, 6, 1, 9, 0),
          ),
        ],
      );
      expect(workout.hasRoute, isTrue);
      expect(workout.sourceId, 'uuid-1');
      expect(workout.type, HealthWorkoutType.run);
      expect(workout.distanceMeters, isNull);
    });

    test('constructs without route — hasRoute is false', () {
      final workout = HealthWorkout(
        sourceId: 'uuid-2',
        type: HealthWorkoutType.other,
        startedAt: start,
        endedAt: end,
        route: const [],
      );
      expect(workout.hasRoute, isFalse);
    });

    test('optional fields are stored', () {
      final workout = HealthWorkout(
        sourceId: 'uuid-3',
        type: HealthWorkoutType.ride,
        startedAt: start,
        endedAt: end,
        route: const [],
        distanceMeters: 15000,
      );
      expect(workout.distanceMeters, 15000);
    });

    HealthWorkout without({
      double? activeDurationSeconds,
      bool routeWithheld = false,
    }) => HealthWorkout(
      sourceId: 'uuid-4',
      type: HealthWorkoutType.run,
      startedAt: start,
      endedAt: end,
      route: const [],
      activeDurationSeconds: activeDurationSeconds,
      routeWithheld: routeWithheld,
    );

    test('a workout without a route is importable', () {
      expect(without().isImportable, isTrue);
    });

    test('a workout whose route is withheld is not importable', () {
      expect(without(routeWithheld: true).isImportable, isFalse);
    });

    test('moving time is the active duration when it is positive', () {
      expect(without(activeDurationSeconds: 3000).movingSeconds, 3000);
    });

    test('moving time falls back to the elapsed time', () {
      expect(without().movingSeconds, 3600);
      expect(without(activeDurationSeconds: 0).movingSeconds, 3600);
    });

    test('moving time keeps the fraction of the elapsed time', () {
      final workout = HealthWorkout(
        sourceId: 'uuid-5',
        type: HealthWorkoutType.run,
        startedAt: start,
        endedAt: start.add(const Duration(milliseconds: 1500)),
        route: const [],
      );
      expect(workout.movingSeconds, 1.5);
    });

    test('heart rate readings are stored', () {
      final workout = HealthWorkout(
        sourceId: 'uuid-6',
        type: HealthWorkoutType.run,
        startedAt: start,
        endedAt: end,
        route: const [],
        heartRate: [TcxTrackPoint(time: start, heartRate: 120)],
      );
      expect(workout.heartRate.single.heartRate, 120);
      expect(without().heartRate, isEmpty);
    });

    group('held back for a late route', () {
      HealthWorkout candidate({
        bool routeMayArrive = true,
        List<HealthRoutePoint> route = const [],
      }) => HealthWorkout(
        sourceId: 'uuid-7',
        type: HealthWorkoutType.run,
        startedAt: start,
        endedAt: end,
        route: route,
        routeMayArrive: routeMayArrive,
      );

      test('is held until the settle period after the end has passed', () {
        final workout = candidate();
        final settled = end.add(healthRouteSettlePeriod);

        expect(workout.isHeldBack(end), isTrue);
        expect(
          workout.isHeldBack(settled.subtract(const Duration(seconds: 1))),
          isTrue,
        );
        expect(workout.isHeldBack(settled), isFalse);
        expect(workout.holdEndsAt, settled);
      });

      test('is never held when the route cannot arrive or has arrived', () {
        expect(candidate(routeMayArrive: false).isHeldBack(end), isFalse);
        expect(
          candidate(
            route: [HealthRoutePoint(latitude: 1, longitude: 2, time: start)],
          ).isHeldBack(end),
          isFalse,
        );
      });
    });
  });
}
