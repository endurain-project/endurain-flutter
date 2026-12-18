import 'dart:convert';

import 'package:endurain/features/activity/models/activity_type.dart';

/// The [count] activity types the activity pickers list first, on the phone
/// and on the watches; every other type is one step further, under "More
/// activities".
///
/// Always [count] distinct types. Immutable: every change returns a new
/// instance, matching the other settings models in this app.
class FavoriteActivityTypes {
  const FavoriteActivityTypes._(this.types);

  /// How many favorites there are.
  static const int count = 4;

  /// The favorites until the user chooses others.
  static const FavoriteActivityTypes defaults = FavoriteActivityTypes._([
    ActivityType.run,
    ActivityType.ride,
    ActivityType.walk,
    ActivityType.hike,
  ]);

  /// Reads a value produced by [toJsonString], as the watches read the copy
  /// the phone sends them (test/fixtures/favorite_activity_type_vectors.json):
  /// the API values it knows, in order and each once, at most [count], then
  /// the [defaults] not already listed up to [count]. `null` or malformed
  /// input keeps none, so a corrupt preference never blocks recording.
  factory FavoriteActivityTypes.fromJsonString(String? source) {
    final types = <ActivityType>[];
    final decoded = _decode(source);
    if (decoded is List) {
      for (final value in decoded) {
        final type = ActivityType.values
            .where((type) => type.apiValue == value)
            .firstOrNull;
        if (type != null && !types.contains(type) && types.length < count) {
          types.add(type);
        }
      }
    }
    for (final type in defaults.types) {
      if (types.length < count && !types.contains(type)) {
        types.add(type);
      }
    }
    return FavoriteActivityTypes._(List.unmodifiable(types));
  }

  /// The favorites in the order the pickers list them.
  final List<ActivityType> types;

  /// The favorites with [type] at [index]. A type that was already a
  /// favorite moves there and the one it replaces takes its old place, so the
  /// favorites stay distinct.
  FavoriteActivityTypes withTypeAt(int index, ActivityType type) {
    final updated = [...types];
    final previous = updated.indexOf(type);
    if (previous != -1) {
      updated[previous] = updated[index];
    }
    updated[index] = type;
    return FavoriteActivityTypes._(List.unmodifiable(updated));
  }

  /// The JSON array of the favorites' API values, the form the phone stores
  /// and sends to the watches.
  String toJsonString() =>
      jsonEncode([for (final type in types) type.apiValue]);

  static Object? _decode(String? source) {
    if (source == null) {
      return null;
    }
    try {
      return jsonDecode(source);
    } on FormatException {
      return null;
    }
  }
}
