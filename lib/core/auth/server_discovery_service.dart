import 'package:endurain/core/config/api_endpoints.dart';
import 'package:endurain/core/config/app_config.dart';
import 'package:endurain/core/diagnostics/diagnostics_service.dart';
import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/core/network/api_response.dart';
import 'package:endurain/core/network/base_http_client.dart';
import 'package:endurain/core/utils/server_url_resolver.dart';
import 'package:http/http.dart' as http;

/// Finds the server behind an address the user typed, so a domain can point at
/// an instance hosted elsewhere (for example on a subdomain).
///
/// The domain publishes `{"url": "https://endurain.example.com"}` at
/// [ApiEndpoints.serverDiscoveryPath]. The document is optional: a domain
/// without a usable one is taken to be the server itself.
class ServerDiscoveryService {
  ServerDiscoveryService({
    required BaseHttpClient client,
    AppConfig config = AppConfig.defaults,
    ApiEndpoints? endpoints,
    DiagnosticsRecorder diagnostics = const NoopDiagnosticsRecorder(),
  }) : _http = client,
       _config = config,
       _endpoints = endpoints ?? ApiEndpoints(config),
       _diagnostics = diagnostics;

  final BaseHttpClient _http;
  final AppConfig _config;
  final ApiEndpoints _endpoints;
  final DiagnosticsRecorder _diagnostics;

  /// Returns the normalized base URL of the server for [serverUrl].
  ///
  /// An address with a path already names an instance, so it is not looked up.
  /// An `https` address is never sent on to an `http` one. A failed lookup
  /// keeps the entered address, as the document is optional; a server that
  /// cannot be reached is reported by the requests that follow.
  Future<String> discover(String serverUrl) async {
    final entered = ServerUrlResolver.normalize(serverUrl, config: _config);
    final enteredUri = Uri.parse(entered);
    if (enteredUri.path.isNotEmpty) {
      return entered;
    }

    final http.Response response;
    try {
      response = await _http.get(
        enteredUri.replace(path: _endpoints.serverDiscoveryPath),
      );
    } on AppException {
      // Already recorded to diagnostics by the client.
      return entered;
    }
    if (response.statusCode != 200) {
      return entered;
    }

    final Object? target;
    try {
      target = ApiResponse.decodeJsonObject(response)['url'];
    } on AppException {
      // Not a discovery document, such as the web app's page for any path.
      return entered;
    }
    if (target == null) {
      return entered;
    }

    final discovered = _usableUrl(target, from: enteredUri);
    if (discovered == null) {
      _diagnostics.recordBreadcrumbSync(
        DiagnosticsEvents.serverDiscoveryRejected,
      );
      return entered;
    }
    return discovered;
  }

  String? _usableUrl(Object target, {required Uri from}) {
    if (target is! String) {
      return null;
    }
    try {
      final url = ServerUrlResolver.normalize(target, config: _config);
      final downgrades =
          from.isScheme('https') && ServerUrlResolver.isPlainHttp(url);
      return downgrades ? null : url;
    } on AppException {
      return null;
    }
  }
}
