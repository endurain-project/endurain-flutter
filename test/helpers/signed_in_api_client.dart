import 'dart:convert';

import 'package:endurain/core/auth/auth_service.dart';
import 'package:endurain/core/auth/auth_session_store.dart';
import 'package:endurain/core/auth/secure_storage_service.dart';
import 'package:endurain/core/network/api_client.dart';
import 'package:endurain/core/network/base_http_client.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// An [ApiClient] signed in to `https://example.test` whose requests [answer]
/// serves.
Future<ApiClient> signedInApiClient(
  Future<http.Response> Function(http.Request request) answer,
) async {
  await signInToTestServer();
  return testServerApiClient(answer);
}

/// Stores a session with `https://example.test`.
Future<void> signInToTestServer() async {
  FlutterSecureStorage.setMockInitialValues(<String, String>{});
  await AuthSessionStore(storage: SecureStorageService()).saveSession(
    origin: 'https://example.test',
    accessToken: 'access-1',
    refreshToken: 'refresh-1',
    sessionId: 'session-1',
    accountId: '42',
    expiresInSeconds: 3600,
  );
}

/// The client of the session [signInToTestServer] stored. A widget test
/// creates it in its own body: a client made in `setUp` lives outside the
/// test's clock, and its requests would never finish under `pump`.
ApiClient testServerApiClient(
  Future<http.Response> Function(http.Request request) answer,
) {
  final storage = SecureStorageService();
  return ApiClient(
    storage: storage,
    authService: AuthService(storage: storage),
    baseClient: BaseHttpClient(httpClient: MockClient(answer)),
  );
}

/// A JSON answer, encoded as the server does.
http.Response jsonResponse(Object? body, {int status = 200}) =>
    http.Response.bytes(
      utf8.encode(jsonEncode(body)),
      status,
      headers: {'content-type': 'application/json; charset=utf-8'},
    );
