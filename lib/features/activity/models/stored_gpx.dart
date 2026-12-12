import 'package:endurain/features/activity/models/activity_track_metrics.dart';

/// A recording's GPX file in local storage and the metrics of its track.
class StoredGpx {
  const StoredGpx({required this.fileName, required this.metrics});

  final String fileName;
  final ActivityTrackMetrics metrics;
}
