import 'package:endurain/features/health/models/health_workout_summary.dart';

class HealthWorkoutPage {
  const HealthWorkoutPage({required this.items, required this.hasMore});

  final List<HealthWorkoutSummary> items;
  final bool hasMore;
}
