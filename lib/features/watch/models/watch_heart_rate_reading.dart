import 'package:endurain/core/utils/json_parsing.dart';
import 'package:endurain/core/utils/tcx_document_builder.dart';

/// One heart-rate reading of a watch session, kept apart from the route
/// points so a session recorded without GPS still carries its heart rate.
class WatchHeartRateReading {
  const WatchHeartRateReading({required this.time, required this.bpm});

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
    return WatchHeartRateReading(time: time, bpm: bpm);
  }

  final DateTime time;
  final int bpm;

  Map<String, Object?> toJson() => {'t': time.toUtcIso8601(), 'bpm': bpm};

  TcxTrackPoint toTrackPoint() => TcxTrackPoint(time: time, heartRate: bpm);
}
