import 'dart:async';
import 'dart:convert';
import 'dart:io';

/// An in-process Endurain server with one account, reached over plain HTTP.
///
/// It runs in the same process as the app, so it is reachable at the loopback
/// address on both the Android emulator and the iOS simulator.
class FakeEndurainServer {
  FakeEndurainServer._(this._server) {
    unawaited(_server.forEach(_handle));
  }

  static Future<FakeEndurainServer> start() async => FakeEndurainServer._(
    await HttpServer.bind(InternetAddress.loopbackIPv4, 0),
  );

  static const _activityId = '3f0f6a58-8f0c-4b8e-9d5b-0a4b7d0c2f11';

  final HttpServer _server;
  final List<String> _uploads = [];

  /// When set, an upload is answered only once this completes.
  Completer<void>? uploadGate;

  /// The body of every upload received, in order.
  List<String> get uploads => List.unmodifiable(_uploads);

  /// The address to type on the sign-in screen.
  String get address => '127.0.0.1:${_server.port}';

  Future<void> close() => _server.close(force: true);

  Future<void> _handle(HttpRequest request) async {
    final path = request.uri.path;
    if (path.endsWith('/activities/upload')) {
      _uploads.add(await utf8.decodeStream(request));
      await uploadGate?.future;
      return _answer(request, {
        'id': 'job-1',
        'status': 'queued',
      }, status: HttpStatus.accepted);
    }
    return _answer(request, _bodyFor(path));
  }

  Object? _bodyFor(String path) {
    if (path.endsWith('/about')) {
      // The app refuses a server older than it supports.
      return {'name': 'Endurain API', 'version': 'v2027.1.0'};
    }
    if (path.endsWith('/public/server-settings')) {
      return {'sso_enabled': false, 'local_login_enabled': true};
    }
    if (path.endsWith('/auth/login')) {
      // A mobile password sign-in answers a session to exchange.
      return {
        'next_step': 'exchange',
        'session_id': 'session-1',
        'device_id': null,
      };
    }
    if (path.endsWith('/session-1/tokens')) {
      return {
        'next_step': 'tokens',
        'access_token': 'access-token',
        'refresh_token': 'refresh-token',
        'session_id': 'session-1',
        'expires_in': 900,
      };
    }
    if (path.endsWith('/auth/logout')) {
      return <String, Object>{};
    }
    if (path.endsWith('/profile')) {
      return {'id': '7c9e6679-7425-40de-944b-e07fc1f90ae7'};
    }
    if (path.endsWith('/public/idp')) {
      // `GET /public/idp` answers a page.
      return {'items': <Object>[], 'total': 0, 'page': 1, 'num_records': 200};
    }
    if (path.endsWith('/jobs/job-1')) {
      return {
        'id': 'job-1',
        'status': 'succeeded',
        'files_failed': 0,
        'activity_ids': [_activityId],
      };
    }
    return null;
  }

  Future<void> _answer(
    HttpRequest request,
    Object? body, {
    int status = HttpStatus.ok,
  }) async {
    if (body == null) {
      request.response.statusCode = HttpStatus.notFound;
    } else {
      request.response.statusCode = status;
      request.response.headers.contentType = ContentType.json;
      request.response.write(jsonEncode(body));
    }
    await request.response.close();
  }
}
