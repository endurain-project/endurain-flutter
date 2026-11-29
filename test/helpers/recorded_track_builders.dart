import 'package:endurain/features/activity/models/activity_track_point.dart';
import 'package:endurain/features/activity/models/activity_type.dart';
import 'package:endurain/features/activity/models/recorded_track.dart';

/// A track of [activityType] holding [segments] in order; an empty list
/// opens an empty segment.
RecordedTrack trackOf(
  List<List<ActivityTrackPoint>> segments, {
  ActivityType? activityType,
}) {
  var track = RecordedTrack(activityType: activityType);
  for (final points in segments) {
    track = points.isEmpty
        ? track.startSegment()
        : track.append([TrackRun(points, startsNewSegment: true)]);
  }
  return track;
}

/// A one-segment track of [points].
RecordedTrack trackOfPoints(
  List<ActivityTrackPoint> points, {
  ActivityType? activityType,
}) => trackOf([points], activityType: activityType);
