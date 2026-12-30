import 'package:endurain/core/utils/json_parsing.dart';

/// One page of a list the server answers.
class HealthPage<T> {
  const HealthPage({required this.items, required this.total, this.next});

  factory HealthPage.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic> item) parse,
  ) {
    return HealthPage(
      items: [
        for (final item in jsonObjects(json['items'], 'items')) parse(item),
      ],
      total: jsonRequiredInt(json['total'], 'total'),
      next: jsonInt(json['next']),
    );
  }

  final List<T> items;

  /// How many items all pages hold.
  final int total;

  /// The number of the next page, or `null` on the last one.
  final int? next;
}
