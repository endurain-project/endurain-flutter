/// Answers of the server's health endpoints, as v2027.1 gives them, for tests
/// to change what they are about.
library;

/// A day's record of any kind: [values] over the members every record has.
Map<String, dynamic> recordJson(
  Map<String, dynamic> values, {
  String id = 'record-1',
  String day = '2026-12-29',
  String source = 'client',
  String sourceId = 'source-phone',
  int version = 1,
}) => {
  'id': id,
  'date': day,
  'source': source,
  'data_source_id': sourceId,
  'user_id': 'user-1',
  'version': version,
  'updated_at': '2026-12-29T22:19:44.523986Z',
  ...values,
};

/// A page of a list.
Map<String, dynamic> pageJson(
  List<Map<String, dynamic>> items, {
  int? total,
  int page = 1,
  int? next,
}) => {
  'items': items,
  'total': total ?? items.length,
  'page': page,
  'num_records': 30,
  'next': next,
};

/// A day of a `/days` list.
Map<String, dynamic> dayJson(String day, List<Map<String, dynamic>> records) =>
    {'date': day, 'records': records};

/// A chart; [values] by day.
Map<String, dynamic> chartJson(
  Map<String, num> values, {
  String bucket = 'day',
}) => {
  'bucket': bucket,
  'points': [
    for (final MapEntry(:key, :value) in values.entries)
      {'date': key, 'value': value},
  ],
};

/// The targets, with [values] set.
Map<String, dynamic> targetsJson([Map<String, dynamic> values = const {}]) => {
  'weight_kg': null,
  'steps': null,
  'sleep_seconds': null,
  'fasting_seconds': null,
  'water_ml': null,
  'poop_count': null,
  'id': 'targets-1',
  'user_id': 'user-1',
  'version': 3,
  'updated_at': '2026-12-29T22:19:47.725182Z',
  ...values,
};

/// Today's values, with [values] set.
Map<String, dynamic> dashboardJson([Map<String, dynamic> values = const {}]) =>
    {
      'sleep': null,
      'weight': null,
      'steps': null,
      'fasting': null,
      'water': null,
      'poop': null,
      'targets': targetsJson(),
      ...values,
    };

/// A night with everything a watch measures, and its stages.
Map<String, dynamic> nightJson({
  String id = 'night-1',
  String day = '2026-12-29',
  String source = 'client',
  Map<String, dynamic> values = const {},
}) => recordJson(
  {
    'sleep_start_time_gmt': '2026-12-28T23:32:00Z',
    'sleep_end_time_gmt': '2026-12-29T05:34:00Z',
    'sleep_start_time_local': '2026-12-29T08:32:00',
    'sleep_end_time_local': '2026-12-29T14:34:00',
    'total_sleep_seconds': 21060,
    'deep_sleep_seconds': 5100,
    'light_sleep_seconds': 11340,
    'rem_sleep_seconds': 4620,
    'awake_sleep_seconds': 660,
    'avg_heart_rate': 63,
    'min_heart_rate': 56,
    'max_heart_rate': 95,
    'avg_spo2_percent': 95.2,
    'lowest_spo2_percent': 89,
    'avg_respiration': 14.7,
    'awake_count': 3,
    'sleep_score_overall': 72,
    'sleep_score_origin': 'endurain',
    'hrv_status': 'BALANCED',
    'overnight_hrv_ms': 48.8,
    'overnight_hrv_sdnn_ms': null,
    'resting_heart_rate': 57,
    'avg_skin_temp_deviation': 0.37,
    'avg_skin_temp_celsius': null,
    'sleep_stages': [
      {
        'stage_type': 'light',
        'start_time_gmt': '2026-12-28T23:32:00Z',
        'end_time_gmt': '2026-12-29T01:00:00Z',
        'duration_seconds': 5280,
      },
      {
        'stage_type': 'deep',
        'start_time_gmt': '2026-12-29T01:00:00Z',
        'end_time_gmt': '2026-12-29T02:25:00Z',
        'duration_seconds': 5100,
      },
    ],
    ...values,
  },
  id: id,
  day: day,
  source: source,
);

/// A fast.
Map<String, dynamic> fastJson({
  String id = 'fast-1',
  String start = '2026-12-29T13:19:44Z',
  String? end,
  String status = 'in_progress',
  int? duration,
  Map<String, dynamic> values = const {},
}) => {
  'id': id,
  'fast_start_time': start,
  'fast_end_time': end,
  'status': status,
  'actual_duration_seconds': duration,
  'fasting_type': '16:8',
  'target_duration_seconds': 57600,
  'notes': null,
  'source': 'manual',
  'user_id': 'user-1',
  'version': 1,
  'updated_at': '2026-12-29T22:19:46.583123Z',
  ...values,
};

/// A bowel movement.
Map<String, dynamic> bowelMovementJson({
  String id = 'poop-1',
  String at = '2026-12-29T07:37:00Z',
  Map<String, dynamic> values = const {},
}) => {
  'id': id,
  'date_time': at,
  'bristol_type': 'type_4',
  'color': 'light_brown',
  'notes': null,
  'source': 'manual',
  'user_id': 'user-1',
  'version': 1,
  'updated_at': '2026-12-29T22:19:47.576772Z',
  ...values,
};

/// A data source; the phone app's own by default.
Map<String, dynamic> sourceJson({
  String id = 'source-phone',
  String kind = 'client',
  Map<String, dynamic> values = const {},
}) => {
  'id': id,
  'kind': kind,
  'provider': null,
  'name': null,
  'api_key_id': null,
  'app_id': kind == 'client' ? 'com.endurain.endurain' : null,
  'app_name': null,
  'origin_app': null,
  'origin_name': null,
  'created_at': '2026-12-01T10:00:00Z',
  'version': 1,
  'updated_at': '2026-12-01T10:00:00Z',
  ...values,
};

/// The order of the sources for a metric.
Map<String, dynamic> orderJson(List<String> sourceIds, {int version = 1}) => {
  'metric': 'steps',
  'data_source_ids': sourceIds,
  'version': version,
};

/// Why the server refuses what clashes with something it has.
Map<String, dynamic> conflictJson() => {
  'type': 'urn:endurain:error:conflict',
  'title': 'Conflict',
  'status': 409,
  'detail': 'Already exists',
};
