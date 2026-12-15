import 'package:endurain/core/utils/json_parsing.dart';
import 'package:endurain/core/utils/tcx_document_builder.dart';

/// One heart-rate reading of a watch session, kept apart from the route
/// points so a session recorded without GPS still carries its heart rate.
class WatchHeartRateReading {
  const WatchHeartRateReading({
    required this.time,
    required this.bpm,
    this.segmentIndex = 0,
  });

  /// Parses a reading of a handoff payload.
  ///
  /// Throws [FormatException] when the time is missing or invalid, or the
  /// heart rate is not a positive number.
  factory WatchHeartRateReading.fromJson(Map<dynamic, dynamic> json) {
    final time = jsonDateTime(json['t']);
    final bpm = jsonInt(json['bpm']);
    if (time == null || bpm == null || bpm <= 0) {
      throw const FormatException('Invalid watch heart-rate reading');
    }
    return WatchHeartRateReading(
      time: time,
      bpm: bpm,
      segmentIndex: jsonInt(json['seg']) ?? 0,
    );
  }

  final DateTime time;
  final int bpm;

  /// The segment of the recording the reading was taken in; a pause starts the
  /// next one.
  final int segmentIndex;

  Map<String, Object?> toJson() => {
    't': time.toUtcIso8601(),
    'bpm': bpm,
    'seg': segmentIndex,
  };

  TcxTrackPoint toTrackPoint() => TcxTrackPoint(time: time, heartRate: bpm);
}
