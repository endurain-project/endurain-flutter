import 'package:endurain/core/utils/json_parsing.dart';

/// A stretch of time from `start` to `end`, the end not before the start.
typedef TimeSpan = ({DateTime start, DateTime end});

/// [spans] as JSON, read back by [timeSpansFromJson].
List<Map<String, Object?>> timeSpansToJson(List<TimeSpan> spans) => [
  for (final span in spans)
    {'start': span.start.toUtcIso8601(), 'end': span.end.toUtcIso8601()},
];

/// The spans in [value] by start, or null when it is not a list. An entry that
/// is malformed, or ends before it starts, is skipped.
List<TimeSpan>? timeSpansFromJson(Object? value) {
  if (value is! List) {
    return null;
  }
  final spans = <TimeSpan>[];
  for (final entry in value) {
    if (entry is! Map) {
      continue;
    }
    final start = jsonDateTime(entry['start']);
    final end = jsonDateTime(entry['end']);
    if (start != null && end != null && !end.isBefore(start)) {
      spans.add((start: start, end: end));
    }
  }
  return spans..sort((a, b) => a.start.compareTo(b.start));
}
