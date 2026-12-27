import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:endurain/core/diagnostics/diagnostics_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Makes the app's connections trust the certificate authorities the user
/// installed in Android's settings, for a server with a private one.
///
/// On Android, Dart trusts only the authorities that come with the system. On
/// iOS it asks the system, which already counts the ones the user trusts, so
/// there is nothing to add there.
///
/// Trust belongs to the Dart isolate, so each engine that reaches the server
/// calls [trustInstalled] first. Every other check, such as the host name and
/// the dates of a certificate, stays as it is.
class UserCertificateService {
  UserCertificateService({
    this._channel = const MethodChannel(channelName),
    this._context,
    this._diagnostics = const NoopDiagnosticsRecorder(),
  });

  /// Mirrored by `UserCertificatesChannel.kt`.
  static const String channelName = 'endurain/user_certificates';

  /// Returns the installed authorities, one PEM text each.
  static const String getUserCertificates = 'getUserCertificates';

  static const Duration _timeout = Duration(seconds: 3);

  final MethodChannel _channel;
  final SecurityContext? _context;
  final DiagnosticsRecorder _diagnostics;

  /// Adds the authorities installed now to the trusted ones. Safe to repeat.
  /// One the user removed stays trusted until the app restarts, since a
  /// [SecurityContext] cannot forget a certificate.
  ///
  /// Never throws and is bounded in time: without the authorities, only a
  /// server that needs one is out of reach, and connecting to it says so.
  Future<void> trustInstalled() async {
    if (defaultTargetPlatform != TargetPlatform.android) {
      return;
    }
    final List<String> certificates;
    try {
      certificates =
          await _channel
              .invokeListMethod<String>(getUserCertificates)
              .timeout(_timeout) ??
          const [];
    } on MissingPluginException catch (error) {
      _recordFailure(error);
      return;
    } on PlatformException catch (error) {
      _recordFailure(error);
      return;
    } on TimeoutException catch (error) {
      _recordFailure(error);
      return;
    }
    final context = _context ?? SecurityContext.defaultContext;
    for (final certificate in certificates) {
      try {
        context.setTrustedCertificatesBytes(utf8.encode(certificate));
      } on TlsException catch (error) {
        _recordFailure(error);
      }
    }
  }

  void _recordFailure(Object error) {
    _diagnostics.recordBreadcrumbSync(
      DiagnosticsEvents.userCertificatesFailed,
      details: diagnosticErrorDetails(error),
    );
  }
}
