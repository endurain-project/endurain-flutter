import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/core/services/platform/device_info_service.dart';
import 'package:endurain/features/health/models/health_data_access_details.dart';
import 'package:endurain/features/health/models/health_data_kind.dart';
import 'package:endurain/features/health/services/health_connect_access_channel.dart';
import 'package:endurain/features/health/services/health_data_types.dart';
import 'package:endurain/features/health/services/health_package_access_adapter.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health/health.dart';

const _readExercise = 'android.permission.health.READ_EXERCISE';
const _readRoutes = 'android.permission.health.READ_EXERCISE_ROUTES';
const _writeExercise = 'android.permission.health.WRITE_EXERCISE';

void main() {
  Matcher throwsCode(AppErrorCode code) =>
      throwsA(isA<AppException>().having((e) => e.code, 'code', code));

  group('iOS', () {
    HealthPackageAccessAdapter adapterFor(
      _FakeHealth health, {
      int iosVersion = 27,
    }) => HealthPackageAccessAdapter(
      health: health,
      healthConnect: _FakeHealthConnect(),
      deviceInfo: _FakeDeviceInfo(iosVersion),
      targetPlatform: () => TargetPlatform.iOS,
    );

    test('asks for the whole HealthKit set in one request', () async {
      final health = _FakeHealth();

      await adapterFor(health).request();

      final expected = healthKitAccessRequest();
      expect(health.requestedTypes, expected.types);
      expect(health.requestedAccess, expected.permissions);
      expect(health.configureCount, 1);
    });

    test('asks again after a failed plugin setup', () async {
      final health = _FakeHealth()..configureError = StateError('no device');
      final adapter = adapterFor(health);
      await expectLater(
        adapter.request(),
        throwsCode(AppErrorCode.healthReadFailed),
      );

      health.configureError = null;
      await adapter.request();

      expect(health.requestedTypes, healthKitAccessRequest().types);
    });

    test('needs a request while HealthKit would show its sheet', () async {
      final health = _FakeHealth(
        requestStatus: HealthAuthorizationRequestStatus.shouldRequest,
      );

      expect(await adapterFor(health).needsRequest(), isTrue);
      expect(health.statusTypes, healthKitAccessRequest().types);
    });

    test('needs no request once every type was asked for', () async {
      final health = _FakeHealth(
        requestStatus: HealthAuthorizationRequestStatus.unnecessary,
      );

      expect(await adapterFor(health).needsRequest(), isFalse);
    });

    test('offers the request when its status cannot be read', () async {
      final health = _FakeHealth(error: PlatformException(code: 'unknown'));

      expect(await adapterFor(health).needsRequest(), isTrue);
    });

    test('reports writing per kind and never claims a read', () async {
      final health = _FakeHealth(
        deniedWrites: {
          HealthDataType.HEART_RATE,
          HealthDataType.DISTANCE_CYCLING,
        },
      );

      final grants = await adapterFor(health).grants();

      expect(grants.read.canInspectIndividualPermissions, isFalse);
      expect(grants.read.kinds, healthKitImportKinds);
      expect(grants.write.kinds, healthKitKindTypes.keys);
      expect(grants.write.allowed, {
        HealthDataKind.workouts,
        HealthDataKind.workoutRoutes,
        HealthDataKind.energy,
      });
      expect(health.checkedAccess.expand((access) => access).toSet(), {
        HealthDataAccess.WRITE,
      });
    });

    test('needs the distance of every sport the app saves', () async {
      for (final type in healthKitShareTypes) {
        final grants = await adapterFor(_FakeHealth(deniedWrites: {type}))
            .grants();

        expect(
          grants.write.allowed,
          hasLength(HealthDataKind.values.length - 1),
          reason: type.name,
        );
      }
    });

    test('leaves out the distances iOS 17 does not have', () async {
      // The plugin reports a type this iOS version lacks as not allowed.
      final allowed = await adapterFor(
        _FakeHealth(deniedWrites: healthKitTypesSinceIos18),
        iosVersion: 17,
      ).grants();
      final denied = await adapterFor(
        _FakeHealth(
          deniedWrites: {
            ...healthKitTypesSinceIos18,
            HealthDataType.DISTANCE_SWIMMING,
          },
        ),
        iosVersion: 17,
      ).grants();

      expect(allowed.write.hasKnownMissing, isFalse);
      expect(
        denied.write.statusOf(HealthDataKind.distance),
        HealthDataAccessStatus.needsAttention,
      );
    });

    test('a missing platform is unavailable', () async {
      final health = _FakeHealth(error: UnsupportedError('no HealthKit'));

      await expectLater(
        adapterFor(health).request(),
        throwsCode(AppErrorCode.healthUnavailable),
      );
    });

    test('a refused request is a permission denial', () async {
      final health = _FakeHealth(
        error: HealthException(
          null,
          'no',
          errorCode: HealthErrorCode.permissionDenied,
        ),
      );

      await expectLater(
        adapterFor(health).request(),
        throwsCode(AppErrorCode.healthPermissionDenied),
      );
    });
  });

  group('Android', () {
    HealthPackageAccessAdapter adapterFor(_FakeHealthConnect healthConnect) =>
        HealthPackageAccessAdapter(
          health: _FakeHealth(),
          healthConnect: healthConnect,
          targetPlatform: () => TargetPlatform.android,
        );

    test('asks Health Connect through the app channel', () async {
      final healthConnect = _FakeHealthConnect();

      await adapterFor(healthConnect).request();

      expect(healthConnect.requestCount, 1);
    });

    test('needs a request until every requested permission is held', () async {
      final missing = _FakeHealthConnect(
        requested: {_readExercise, _readRoutes},
        granted: {_readExercise},
      );
      final held = _FakeHealthConnect(
        requested: {_readExercise},
        granted: {_readExercise, 'other'},
      );

      expect(await adapterFor(missing).needsRequest(), isTrue);
      expect(await adapterFor(held).needsRequest(), isFalse);
    });

    test('reports every kind, routes too, from what is granted', () async {
      final grants = await adapterFor(
        _FakeHealthConnect(
          requested: {_readExercise, _writeExercise},
          granted: {_readExercise, _readRoutes, _writeExercise},
        ),
      ).grants();

      expect(grants.read.kinds, healthConnectReadPermissions.keys);
      expect(grants.read.allowed, {
        HealthDataKind.workouts,
        HealthDataKind.workoutRoutes,
      });
      expect(
        grants.read.statusOf(HealthDataKind.heartRate),
        HealthDataAccessStatus.needsAttention,
      );
      expect(grants.write.kinds, healthConnectWritePermissions.keys);
      expect(grants.write.allowed, {HealthDataKind.workouts});
    });
  });
}

class _FakeDeviceInfo extends DeviceInfoService {
  _FakeDeviceInfo(this.version);

  final int version;

  @override
  Future<int> iosMajorVersion() async => version;
}

class _FakeHealthConnect extends HealthConnectAccessChannel {
  _FakeHealthConnect({this.requested = const {}, this.granted = const {}});

  final Set<String> requested;
  final Set<String> granted;
  int requestCount = 0;

  @override
  Future<HealthConnectPermissions> status() async =>
      (requested: requested, granted: granted);

  @override
  Future<HealthConnectPermissions> request() async {
    requestCount++;
    return status();
  }
}

class _FakeHealth extends Health {
  _FakeHealth({this.requestStatus, this.error, this.deniedWrites = const {}});

  final HealthAuthorizationRequestStatus? requestStatus;

  /// Thrown by every permission call when set.
  final Object? error;

  /// Types whose write HealthKit reports as not allowed.
  final Set<HealthDataType> deniedWrites;

  /// Thrown by [configure] when set.
  Object? configureError;
  int configureCount = 0;
  List<HealthDataType>? requestedTypes;
  List<HealthDataAccess>? requestedAccess;
  List<HealthDataType>? statusTypes;
  final List<List<HealthDataAccess>> checkedAccess = [];

  void _maybeThrow() {
    if (error case final error?) {
      Error.throwWithStackTrace(error, StackTrace.current);
    }
  }

  @override
  Future<void> configure() async {
    configureCount++;
    if (configureError case final error?) {
      Error.throwWithStackTrace(error, StackTrace.current);
    }
  }

  @override
  Future<bool> requestAuthorization(
    List<HealthDataType> types, {
    List<HealthDataAccess>? permissions,
  }) async {
    _maybeThrow();
    requestedTypes = types;
    requestedAccess = permissions;
    return true;
  }

  @override
  Future<HealthAuthorizationRequestStatus?> getRequestStatusForAuthorization(
    List<HealthDataType> types, {
    List<HealthDataAccess>? permissions,
  }) async {
    _maybeThrow();
    statusTypes = types;
    return requestStatus;
  }

  @override
  Future<bool?> hasPermissions(
    List<HealthDataType> types, {
    List<HealthDataAccess>? permissions,
  }) async {
    _maybeThrow();
    checkedAccess.add(permissions!);
    return !types.any(deniedWrites.contains);
  }
}
