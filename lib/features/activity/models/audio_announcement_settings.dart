import 'dart:convert';

import 'package:endurain/features/activity/models/activity_type.dart';

/// Persisted audio-announcement preferences: a master on/off switch, whether
/// other audio should duck while speaking, and a per-[ActivityType] on/off.
///
/// What an announcement is spoken at is the type's `SplitInterval`; this holds
/// only whether it is spoken at all.
///
/// Immutable: every mutation returns a new instance, matching the other
/// settings models in this app (see `LocalActivityRecord.copyWith`).
class AudioAnnouncementSettings {
  const AudioAnnouncementSettings({
    this.masterEnabled = false,
    this.duckOtherAudio = true,
    Map<ActivityType, bool> enabledByActivityType = const {},
  }) : _enabledByActivityType = enabledByActivityType;

  /// Defaults: globally disabled, ducking enabled, and every type announcing
  /// except [ActivityType.other].
  factory AudioAnnouncementSettings.defaults() =>
      const AudioAnnouncementSettings();

  /// Parses a value previously produced by [toJsonString]. Falls back to
  /// [AudioAnnouncementSettings.defaults] for `null`, empty, or malformed
  /// input so a corrupt preference never blocks recording.
  ///
  /// A value stored before the split length moved to `SplitSettings` keeps
  /// the per-type on/off it held inside each stored interval.
  factory AudioAnnouncementSettings.fromJsonString(String? source) {
    if (source == null || source.isEmpty) {
      return AudioAnnouncementSettings.defaults();
    }
    try {
      final decoded = jsonDecode(source);
      if (decoded is! Map) {
        return AudioAnnouncementSettings.defaults();
      }
      return AudioAnnouncementSettings(
        masterEnabled: decoded['masterEnabled'] == true,
        duckOtherAudio: decoded['duckOtherAudio'] != false,
        enabledByActivityType: _parseEnabled(decoded),
      );
    } on FormatException {
      return AudioAnnouncementSettings.defaults();
    }
  }

  static Map<ActivityType, bool> _parseEnabled(Map<Object?, Object?> decoded) {
    final enabled = decoded['enabled'];
    final intervals = decoded['intervals'];
    final source = enabled is Map ? enabled : intervals;
    if (source is! Map) {
      return const {};
    }
    return {
      for (final entry in source.entries)
        ActivityType.fromApiValue(entry.key as String?): switch (entry.value) {
          final bool flag => flag,
          final Map<Object?, Object?> interval => interval['enabled'] != false,
          _ => true,
        },
    };
  }

  final bool masterEnabled;
  final bool duckOtherAudio;
  final Map<ActivityType, bool> _enabledByActivityType;

  /// Whether announcements are spoken for [type]: the stored choice, or on for
  /// every type but [ActivityType.other] until the user chooses.
  bool enabledFor(ActivityType type) =>
      _enabledByActivityType[type] ?? type != ActivityType.other;

  AudioAnnouncementSettings copyWith({
    bool? masterEnabled,
    bool? duckOtherAudio,
  }) {
    return AudioAnnouncementSettings(
      masterEnabled: masterEnabled ?? this.masterEnabled,
      duckOtherAudio: duckOtherAudio ?? this.duckOtherAudio,
      enabledByActivityType: _enabledByActivityType,
    );
  }

  /// Returns a copy with announcements for [type] switched on or off.
  AudioAnnouncementSettings withEnabled(ActivityType type, bool enabled) {
    return AudioAnnouncementSettings(
      masterEnabled: masterEnabled,
      duckOtherAudio: duckOtherAudio,
      enabledByActivityType: {..._enabledByActivityType, type: enabled},
    );
  }

  String toJsonString() {
    return jsonEncode({
      'masterEnabled': masterEnabled,
      'duckOtherAudio': duckOtherAudio,
      'enabled': {
        for (final entry in _enabledByActivityType.entries)
          entry.key.apiValue: entry.value,
      },
    });
  }
}
