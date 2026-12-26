import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/core/services/platform/device_info_service.dart';
import 'package:endurain/features/health/models/health_data_access_details.dart';
import 'package:endurain/features/health/models/health_data_kind.dart';
import 'package:endurain/features/health/services/health_access_adapter.dart';
import 'package:endurain/features/health/services/health_connect_access_channel.dart';
import 'package:endurain/features/health/services/health_data_types.dart';
import 'package:endurain/features/health/services/health_read_failure.dart';
import 'package:flutter/foundation.dart';
import 'package:health/health.dart';

/// [HealthAccessAdapter] for HealthKit, through the `health` package, and
/// Health Connect, through the app's own [HealthConnectAccessChannel].
class HealthPackageAccessAdapter implements HealthAccessAdapter {
  HealthPackageAccessAdapter({
    Health? health,
    HealthConnectAccessChannel healthConnect =
        const HealthConnectAccessChannel(),
    DeviceInfoService? deviceInfo,
    TargetPlatform Function()? targetPlatform,
  }) : _health = health ?? Health(),
       _healthConnect = healthConnect,
       _deviceInfo = deviceInfo ?? DeviceInfoService(),
       _targetPlatform = targetPlatform ?? (() => defaultTargetPlatform);

  final Health _health;
  final HealthConnectAccessChannel _healthConnect;
  final DeviceInfoService _deviceInfo;
  final TargetPlatform Function() _targetPlatform;
  Future<void>? _configureOnce;

  bool get _isAndroid => _targetPlatform() == TargetPlatform.android;

  /// The `health` package needs [Health.configure] once before other calls.
  Future<void> _ensureConfigured() => _configureOnce ??= _health.configure();

  @override
  Future<HealthAccessGrants> grants() async {
    if (_isAndroid) return _healthConnectGrants(await _healthConnect.status());
    return (
      read: const HealthDataAccessDetails.systemManaged(healthKitImportKinds),
      write: await _healthKitWrites(),
    );
  }

  @override
  Future<bool> needsRequest() async {
    try {
      if (_isAndroid) {
        final status = await _healthConnect.status();
        return !status.granted.containsAll(status.requested);
      }
      await _ensureConfigured();
      final request = healthKitAccessRequest();
      final status = await _health.getRequestStatusForAuthorization(
        request.types,
        permissions: request.permissions,
      );
      return status != HealthAuthorizationRequestStatus.unnecessary;
    } catch (_) {
      // Unknown: offering it is harmless, it shows nothing once all is asked.
      return true;
    }
  }

  @override
  Future<void> request() async {
    if (_isAndroid) {
      await _healthConnect.request();
      return;
    }
    try {
      await _ensureConfigured();
      final request = healthKitAccessRequest();
      await _health.requestAuthorization(
        request.types,
        permissions: request.permissions,
      );
    } catch (e) {
      if (isHealthPlatformUnavailable(e)) {
        throw AppException(AppErrorCode.healthUnavailable, cause: e);
      }
      throw healthReadFailed(e);
    }
  }

  /// HealthKit reports writing per type; a kind is allowed when all of its
  /// types that this iOS version has are.
  Future<HealthDataAccessDetails> _healthKitWrites() async {
    await _ensureConfigured();
    final hasIos18Types = await _deviceInfo.iosMajorVersion() >= 18;
    final allowed = <HealthDataKind>{};
    for (final MapEntry(key: kind, value: kindTypes)
        in healthKitKindTypes.entries) {
      final types = [
        for (final type in kindTypes)
          if (hasIos18Types || !healthKitTypesSinceIos18.contains(type)) type,
      ];
      final granted = await _health.hasPermissions(
        types,
        permissions: List.filled(types.length, HealthDataAccess.WRITE),
      );
      if (granted ?? false) allowed.add(kind);
    }
    return HealthDataAccessDetails(
      kinds: healthKitKindTypes.keys.toList(),
      allowed: allowed,
    );
  }

  /// Every kind the app reads and writes, allowed when Health Connect grants
  /// its permission. Route reading is never in the request, since Health
  /// Connect allows it only in its own settings, but is still reported.
  static HealthAccessGrants _healthConnectGrants(
    HealthConnectPermissions status,
  ) {
    HealthDataAccessDetails details(Map<HealthDataKind, String> permissions) =>
        HealthDataAccessDetails(
          kinds: permissions.keys.toList(),
          allowed: {
            for (final MapEntry(:key, :value) in permissions.entries)
              if (status.granted.contains(value)) key,
          },
        );

    return (
      read: details(healthConnectReadPermissions),
      write: details(healthConnectWritePermissions),
    );
  }
}
