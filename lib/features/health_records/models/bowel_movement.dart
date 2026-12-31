import 'package:endurain/core/utils/json_parsing.dart';
import 'package:endurain/features/health_records/models/health_entry.dart';

/// The colors a bowel movement can be logged with.
enum StoolColor {
  brown('brown'),
  darkBrown('dark_brown'),
  lightBrown('light_brown'),
  yellow('yellow'),
  green('green'),
  black('black'),
  red('red'),
  white('white');

  const StoolColor(this.wireName);

  /// The server's name.
  final String wireName;

  static StoolColor? fromJson(Object? value) =>
      values.where((color) => color.wireName == value).firstOrNull;
}

/// One bowel movement, as the user logged it.
class BowelMovement implements HealthEntry {
  const BowelMovement({
    required this.id,
    required this.version,
    required this.occurredAt,
    this.bristolType,
    this.color,
    this.notes,
  });

  factory BowelMovement.fromJson(Map<String, dynamic> json) {
    return BowelMovement(
      id: jsonRequiredString(json['id'], 'id'),
      version: jsonRequiredInt(json['version'], 'version'),
      occurredAt: jsonRequiredDateTime(json['date_time'], 'date_time'),
      bristolType: _bristolNumber(json['bristol_type']),
      color: StoolColor.fromJson(json['color']),
      notes: jsonString(json['notes']),
    );
  }

  /// The types of the Bristol stool scale.
  static const int bristolTypeCount = 7;

  static const String _bristolPrefix = 'type_';

  static int? _bristolNumber(Object? value) =>
      value is String && value.startsWith(_bristolPrefix)
      ? int.tryParse(value.substring(_bristolPrefix.length))
      : null;

  /// The server's name of the Bristol type [number].
  static String bristolWireName(int number) => '$_bristolPrefix$number';

  @override
  final String id;
  @override
  final int version;
  final DateTime occurredAt;

  /// 1 to [bristolTypeCount] on the Bristol stool scale.
  final int? bristolType;
  final StoolColor? color;
  final String? notes;
}
