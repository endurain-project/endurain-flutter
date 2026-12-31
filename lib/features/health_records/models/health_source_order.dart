import 'package:endurain/core/utils/json_parsing.dart';
import 'package:endurain/features/health_records/models/health_data_source.dart';

/// Which source gives a day its value when several have one: the first in the
/// user's order for the metric.
class HealthSourceOrder {
  const HealthSourceOrder({required this.version, required this.sourceIds});

  factory HealthSourceOrder.fromJson(Map<String, dynamic> json) {
    final ids = json['data_source_ids'];
    if (ids is! List) {
      throw const FormatException('Invalid required field: data_source_ids');
    }
    return HealthSourceOrder(
      version: jsonRequiredInt(json['version'], 'version'),
      sourceIds: [
        for (final id in ids) jsonRequiredString(id, 'data_source_ids'),
      ],
    );
  }

  /// The version an edit is checked against.
  final int version;

  /// The sources the user put in order. Those left out come after them.
  final List<String> sourceIds;

  /// [sources] in the order the server goes through them: the user's, then
  /// what they typed in, the services, and the apps, each by age.
  List<HealthDataSource> applyTo(List<HealthDataSource> sources) {
    final byId = {for (final source in sources) source.id: source};
    final listed = [for (final id in sourceIds) ?byId[id]];
    final rest =
        [
          for (final source in sources)
            if (!sourceIds.contains(source.id)) source,
        ]..sort((a, b) {
          final byKind = _rank(a).compareTo(_rank(b));
          return byKind != 0 ? byKind : a.createdAt.compareTo(b.createdAt);
        });
    return [...listed, ...rest];
  }

  static int _rank(HealthDataSource source) =>
      (source.kind ?? HealthDataSourceKind.client).index;
}
