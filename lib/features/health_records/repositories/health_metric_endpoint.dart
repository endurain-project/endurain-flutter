import 'package:endurain/core/config/api_endpoints.dart';
import 'package:endurain/features/health_records/models/health_metric.dart';

/// Where the server keeps the records of a metric.
extension HealthMetricEndpoint on HealthMetric {
  String recordsEndpoint(ApiEndpoints endpoints) => switch (this) {
    // What is measured in a night is kept with it.
    HealthMetric.sleep ||
    HealthMetric.restingHeartRate ||
    HealthMetric.overnightHrv => endpoints.healthSleepEndpoint,
    HealthMetric.weight => endpoints.healthWeightEndpoint,
    HealthMetric.steps => endpoints.healthStepsEndpoint,
    HealthMetric.water => endpoints.healthWaterEndpoint,
    HealthMetric.fasting => endpoints.healthFastingEndpoint,
    HealthMetric.bowelMovements => endpoints.healthBowelMovementsEndpoint,
  };
}
