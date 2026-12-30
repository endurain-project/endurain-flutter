import 'package:endurain/core/utils/json_parsing.dart';

/// Where a health record comes from.
enum HealthDataSourceKind {
  /// The user, who typed it in.
  manual,

  /// A service the server syncs with, such as Garmin Connect.
  provider,

  /// An app or an API key that sent it.
  client;

  static HealthDataSourceKind? fromJson(Object? value) =>
      values.where((kind) => kind.name == value).firstOrNull;
}

/// One of the user's sources of health data.
class HealthDataSource {
  const HealthDataSource({
    required this.id,
    required this.version,
    required this.kind,
    required this.createdAt,
    this.provider,
    this.name,
    this.appId,
    this.appName,
    this.originApp,
    this.originName,
  });

  factory HealthDataSource.fromJson(Map<String, dynamic> json) {
    return HealthDataSource(
      id: jsonRequiredString(json['id'], 'id'),
      version: jsonRequiredInt(json['version'], 'version'),
      kind: HealthDataSourceKind.fromJson(json['kind']),
      createdAt: jsonRequiredDateTime(json['created_at'], 'created_at'),
      provider: jsonString(json['provider']),
      name: jsonString(json['name']),
      appId: jsonString(json['app_id']),
      appName: jsonString(json['app_name']),
      originApp: jsonString(json['origin_app']),
      originName: jsonString(json['origin_name']),
    );
  }

  final String id;

  /// The version an edit is checked against.
  final int version;

  /// `null` for a kind this app does not know.
  final HealthDataSourceKind? kind;
  final DateTime createdAt;

  /// The service's name on the server, such as `garmin`.
  final String? provider;

  /// The user's own label.
  final String? name;
  final String? appId;

  /// The name the app or the API key gave itself.
  final String? appName;

  /// The app the data was read from, when another one sent it.
  final String? originApp;
  final String? originName;
}
