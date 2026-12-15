import 'package:endurain/features/activity/models/activity_track_metrics.dart';

/// A stored activity file and the metrics of its track.
class StoredActivityFile {
  const StoredActivityFile({required this.fileName, required this.metrics});

  final String fileName;
  final ActivityTrackMetrics metrics;
}
