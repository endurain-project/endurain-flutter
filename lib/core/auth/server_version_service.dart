import 'package:endurain/core/auth/secure_storage_service.dart';
import 'package:endurain/core/config/api_endpoints.dart';
import 'package:endurain/core/config/app_config.dart';
import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/core/models/server_version.dart';
import 'package:endurain/core/network/base_http_client.dart';
import 'package:endurain/core/utils/server_url_resolver.dart';
import 'package:http/http.dart' as http;

/// Reads the release of the Endurain server, so the app can refuse a server
/// older than [ServerVersion.minimumSupported] instead of failing later.
class ServerVersionService {
  ServerVersionService({
    SecureStorageService? storage,
    ServerUrlResolver? urlResolver,
    BaseHttpClient? baseClient,
    http.Client? httpClient,
    AppConfig config = AppConfig.defaults,
    ApiEndpoints? endpoints,
  }) : _urlResolver =
           urlResolver ??
           ServerUrlResolver(
             storage: storage ?? SecureStorageService(),
             config: config,
           ),
       _http = baseClient ?? BaseHttpClient(httpClient: httpClient),
       _endpoints = endpoints ?? ApiEndpoints(config);

  final ServerUrlResolver _urlResolver;
  final BaseHttpClient _http;
  final ApiEndpoints _endpoints;

  /// Reads the version of [serverUrl], or of the stored server when omitted.
  ///
  /// A refused request is [AppErrorCode.fetchServerSettingsFailed], as for
  /// the server settings this check comes before: to the user both are the
  /// app failing to learn about the server. A version that cannot be read is
  /// [AppErrorCode.unexpectedResponseFormat].
  Future<ServerVersion> getServerVersion({String? serverUrl}) async {
    final url = await _urlResolver.resolve(serverUrl: serverUrl);
    final about = await _http.getJsonObject(
      Uri.parse('$url${_endpoints.aboutEndpoint}'),
      failureCode: AppErrorCode.fetchServerSettingsFailed,
    );
    final version = ServerVersion.tryParse(about['version']);
    if (version == null) {
      throw const AppException(
        AppErrorCode.unexpectedResponseFormat,
        details: 'version',
      );
    }
    return version;
  }

  /// Throws [AppErrorCode.serverVersionUnsupported], with the server's
  /// version as its details, when [serverUrl] is older than this app
  /// supports.
  Future<void> ensureSupported({String? serverUrl}) async {
    final version = await getServerVersion(serverUrl: serverUrl);
    if (!version.isSupported) {
      throw unsupported(version);
    }
  }

  /// The failure for a server of [version], older than this app supports.
  static AppException unsupported(ServerVersion version) => AppException(
    AppErrorCode.serverVersionUnsupported,
    details: version.toString(),
  );
}
