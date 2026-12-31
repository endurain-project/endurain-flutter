import 'package:endurain/core/constants/api_constants.dart';
import 'package:endurain/features/health_records/models/health_data_source.dart';
import 'package:endurain/l10n/app_localizations.dart';

/// Names a source of health data, as the web app does.
extension HealthDataSourceLabel on HealthDataSource {
  /// Names of what this app knows by its id on the server. Whatever is not
  /// listed is shown by the name it has there.
  static const Map<String, String> _providerNames = {
    'garmin': 'Garmin Connect',
    'strava': 'Strava',
  };
  static const Map<String, String> _appNames = {
    ApiConstants.appId: 'Endurain Mobile',
    'com.endurain.web': 'Endurain Web',
  };

  /// The name to show. What Endurain Mobile read from another app carries
  /// that app's name alone: here it is clear who sent it.
  String localizedLabel(AppLocalizations l10n) {
    final provider = this.provider;
    if (provider != null) return _providerNames[provider] ?? provider;
    if (kind == HealthDataSourceKind.manual) return l10n.healthSourceManual;
    final origin = originName ?? originApp;
    if (origin == null) return _sender(l10n);
    if (appId == ApiConstants.appId && name == null) return origin;
    return l10n.healthSourceVia(origin, _sender(l10n));
  }

  /// The name of the app or the API key that sent the data.
  String _sender(AppLocalizations l10n) {
    final appId = this.appId;
    final appName = this.appName;
    return name ??
        _appNames[appId] ??
        switch ((appId, appName)) {
          (null, final name?) => name,
          // Anyone can pick a name, so the id stands beside it.
          (final id?, final name?) => '$name ($id)',
          (final id?, null) => id,
          (null, null) => l10n.healthSourceUnnamed,
        };
  }
}
