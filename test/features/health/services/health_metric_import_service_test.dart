import 'dart:async';

import 'package:endurain/core/auth/auth_session_store.dart';
import 'package:endurain/core/auth/secure_storage_service.dart';
import 'package:endurain/core/config/api_endpoints.dart';
import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/core/models/auth_session.dart';
import 'package:endurain/core/models/calendar_day.dart';
import 'package:endurain/core/utils/sqlite_database_handle.dart';
import 'package:endurain/features/health/models/health_metric_entry.dart';
import 'package:endurain/features/health/models/health_metric_kind.dart';
import 'package:endurain/features/health/models/health_metric_range.dart';
import 'package:endurain/features/health/models/health_metric_span.dart';
import 'package:endurain/features/health/models/health_sdk_status.dart';
import 'package:endurain/features/health/repositories/health_import_database.dart';
import 'package:endurain/features/health/repositories/health_metric_repository.dart';
import 'package:endurain/features/health/repositories/health_metric_settings_repository.dart';
import 'package:endurain/features/health/repositories/sqflite_health_metric_store.dart';
import 'package:endurain/features/health/services/health_metric_import_service.dart';
import 'package:endurain/features/health/services/health_metric_reader.dart';
import 'package:endurain/features/health/services/health_metric_sender.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../../helpers/fake_preferences_store.dart';
import '../../../helpers/recording_diagnostics.dart';
import '../../../helpers/signed_in_api_client.dart';
import '../fakes/fake_health_import_server.dart';
import '../fakes/fake_health_metric_adapter.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();

  const otherProfile = ConnectionProfile(
    id: 'other',
    origin: 'https://other.test',
    kind: ConnectionKind.selfHosted,
  );
  final today = CalendarDay(2026, 12, 29);

  late FakeHealthMetricAdapter phone;
  late FakeHealthImportServer server;
  late SqliteDatabaseHandle database;
  late HealthMetricRepository repository;
  late HealthMetricSettingsRepository settings;
  late HealthMetricImportService service;
  late ConnectionProfile profile;
  late ConnectionProfile? activeProfile;
  late HealthSdkStatus sdkStatus;
  late Future<HealthSdkStatus> Function()? readSdkStatus;
  late List<Duration> waits;
  late Future<void> Function(Duration duration) wait;
  late int serverChanges;
  late DateTime now;

  Future<HealthMetricImportService> makeService({bool enabled = true}) async {
    final client = testServerApiClient(server.answer);
    return HealthMetricImportService(
      adapter: phone,
      reader: HealthMetricReader(adapter: phone),
      sender: HealthMetricSender(
        apiClient: client,
        endpoints: ApiEndpoints.defaults,
        wait: (duration) => wait(duration),
      ),
      repository: repository,
      settings: settings,
      sdkStatus: () => readSdkStatus?.call() ?? Future.value(sdkStatus),
      activeConnectionProfile: () async => activeProfile,
      diagnostics: RecordingDiagnostics(),
      healthSyncEnabled: enabled,
      onServerChanged: () => serverChanges++,
      now: () => now,
    );
  }

  setUp(() async {
    await signInToTestServer();
    final storage = SecureStorageService();
    profile = (await AuthSessionStore(storage: storage).readSession())!.profile;
    activeProfile = profile;
    phone = FakeHealthMetricAdapter();
    server = FakeHealthImportServer(today: today);
    database = healthImportDatabase(
      databaseFactory: databaseFactoryFfiNoIsolate,
      databasePath: inMemoryDatabasePath,
    );
    repository = HealthMetricRepository(
      store: SqfliteHealthMetricStore(database: database),
    );
    settings = HealthMetricSettingsRepository(
      preferences: FakePreferencesStore(),
      storage: storage,
    );
    sdkStatus = HealthSdkStatus.available;
    readSdkStatus = null;
    waits = [];
    wait = (duration) async => waits.add(duration);
    serverChanges = 0;
    now = DateTime(2026, 12, 29, 9, 36);
    service = await makeService();
    await service.setUp();
  });

  tearDown(() => database.close());

  Future<List<HealthMetricEntry>> ledger() =>
      repository.list(profile.id, offset: 0, limit: 1000);

  void addSteps(int days) {
    for (var ago = 0; ago < days; ago++) {
      phone.steps[today.addDays(-ago)] = 5000 + ago;
    }
  }

  group('an import of a range', () {
    test('sends every day once, and remembers it', () async {
      addSteps(3);
      phone.addWeight(today, 70.4);

      await service.importRange();

      expect(server.imports, hasLength(2));
      expect(server.imports.first, {
        'origin_app': 'com.apple.health',
        'origin_name': 'Apple Health',
        'steps': [
          {'date': '2026-12-29', 'steps': 5000},
          {'date': '2026-12-28', 'steps': 5001},
          {'date': '2026-12-27', 'steps': 5002},
        ],
      });
      expect(server.imports.last['weight'], [
        {'date': '2026-12-29', 'weight_kg': 70.4},
      ]);
      final entries = await ledger();
      expect(entries, hasLength(4));
      expect(entries.every((entry) => entry.error == null), isTrue);
      expect(entries.first.updatedAt.isAtSameMomentAs(now), isTrue);

      final status = service.status.value;
      expect(status.isRunning, isFalse);
      expect(status.lastImportAt, now.toUtc());
      expect(status.error, isNull);
      expect(serverChanges, 1);

      await service.importRange();
      expect(server.imports, hasLength(2));
      expect(serverChanges, 1);
    });

    test('sends a value again when it changed', () async {
      addSteps(2);
      await service.importRange();
      phone.steps[today] = 9000;

      await service.importRange();

      expect(server.imports.last['steps'], [
        {'date': '2026-12-29', 'steps': 9000},
      ]);
    });

    test('walks back in windows one request can hold', () async {
      addSteps(90);
      await settings.setRange(profile.id, HealthMetricRange.last90Days);
      final progress = <(int, int)>[];
      service.status.addListener(() {
        if (service.status.value.progress case final value?) {
          progress.add((value.done, value.total));
        }
      });

      await service.importRange();

      expect(phone.reads, [
        (first: today.addDays(-30), last: today),
        (first: today.addDays(-61), last: today.addDays(-31)),
        (first: today.addDays(-89), last: today.addDays(-62)),
      ]);
      expect(server.imports.map((body) => (body['steps'] as List).length), [
        31,
        31,
        28,
      ]);
      expect(progress, [(0, 90), (31, 90), (62, 90), (90, 90)]);
    });

    test('goes back to the first data when all of it is wanted', () async {
      phone.steps[today.addDays(-400)] = 1;
      await settings.setRange(profile.id, HealthMetricRange.all);

      await service.importRange();

      expect(phone.reads.last.first, today.addDays(-400));
      expect(server.records, hasLength(1));
    });

    test('goes on where it was stopped, after the recent days', () async {
      addSteps(90);
      await settings.setRange(profile.id, HealthMetricRange.last90Days);
      phone.beforeRead = () async {
        if (phone.reads.length == 2) service.cancelImport();
      };
      await service.importRange();
      // What was read before the stop is not sent.
      expect(server.imports, hasLength(1));
      expect(service.status.value.lastImportAt, isNull);
      expect(service.status.value.error, isNull);

      phone
        ..reads.clear()
        ..beforeRead = null;
      await service.importRange();

      expect(phone.reads, [
        (first: today.addDays(-30), last: today),
        (first: today.addDays(-61), last: today.addDays(-31)),
        (first: today.addDays(-89), last: today.addDays(-62)),
      ]);
      expect((await ledger()), hasLength(90));
    });

    test('reads again what of a kind could not be read before', () async {
      addSteps(90);
      phone
        ..addWeight(today.addDays(-45), 70)
        ..readableFrom[HealthMetricKind.weight] = today.addDays(-10);
      await settings.setRange(profile.id, HealthMetricRange.last90Days);
      phone.beforeRead = () async {
        if (phone.reads.last.last.isBefore(today.addDays(-40))) {
          service.cancelImport();
        }
      };
      await service.importRange();
      phone
        ..beforeRead = null
        ..readableFrom.clear();

      await service.importRange();

      expect(
        (await ledger()).map((entry) => entry.kind),
        contains(HealthMetricKind.weight),
      );
    });

    test('skips the days an interrupted import went through', () async {
      addSteps(90);
      await settings.setRange(profile.id, HealthMetricRange.last90Days);
      phone.beforeRead = () async {
        if (phone.reads.length == 3) service.cancelImport();
      };
      await service.importRange();
      phone
        ..reads.clear()
        ..beforeRead = null;

      await service.importRange();

      expect(phone.reads, [
        (first: today.addDays(-30), last: today),
        (first: today.addDays(-89), last: today.addDays(-62)),
      ]);

      // Finished, so the next one reads everything again.
      phone.reads.clear();
      await service.importRange();
      expect(phone.reads, hasLength(3));
    });

    test('begins anew when another kind was switched on meanwhile', () async {
      addSteps(90);
      await settings.setRange(profile.id, HealthMetricRange.last90Days);
      phone.beforeRead = () async {
        if (phone.reads.length == 3) service.cancelImport();
      };
      await service.importRange();
      phone
        ..reads.clear()
        ..beforeRead = null;
      await settings.setKinds(profile.id, HealthMetricKind.values.toSet());

      await service.importRange();

      expect(phone.reads, hasLength(3));
    });

    test('sends only the kinds that are switched on', () async {
      addSteps(1);
      phone.addWeight(today, 70);
      await settings.setKinds(profile.id, {HealthMetricKind.weight});

      await service.importRange();

      expect(server.imports.single.keys, contains('weight'));
      expect(server.imports.single.keys, isNot(contains('steps')));
    });
  });

  group('a refused request', () {
    test('goes in halves until the refused record is alone', () async {
      addSteps(30);
      server.isInvalid = (record) => record['date'] == '2026-12-10';

      await service.importRange();

      final entries = await ledger();
      expect(entries, hasLength(30));
      final refused = entries.where((entry) => entry.error != null).single;
      expect(refused.day, CalendarDay(2026, 12, 10));
      expect(refused.error, AppErrorCode.healthDataRefused);
      expect(server.records, hasLength(29));
      expect(server.imports.length, lessThan(14));
      expect(service.status.value.error, isNull);

      // Not sent again until it changes.
      final sent = server.imports.length;
      await service.importRange();
      expect(server.imports, hasLength(sent));
      phone.steps[CalendarDay(2026, 12, 10)] = 1;
      server.isInvalid = (_) => false;
      await service.importRange();
      expect((await ledger()).every((entry) => entry.error == null), isTrue);
    });

    test('is sent again when the user asks', () async {
      addSteps(2);
      server.isInvalid = (record) => record['date'] == '$today';
      await service.importRange();
      final refused = (await ledger()).first;
      expect(refused.error, isNotNull);

      server.isInvalid = (_) => false;
      await service.retry(refused.key);

      expect(server.imports.last['steps'], [
        {'date': '$today', 'steps': 5000},
      ]);
      expect((await ledger()).first.error, isNull);
    });

    test('is forgotten when the phone no longer has it', () async {
      addSteps(1);
      server.isInvalid = (_) => true;
      await service.importRange();
      phone.steps.clear();

      await service.retry((await ledger()).single.key);

      expect(await ledger(), isEmpty);
    });
  });

  group("the server's day", () {
    test('a day it does not tell and has not reached is sent later', () async {
      addSteps(10);
      server.today = today.addDays(-1);

      await service.importRange();

      expect(server.imports, hasLength(3));
      expect((await ledger()), hasLength(9));
      expect(service.status.value.error, isNull);

      server.today = today;
      await service.importRange();
      expect((await ledger()), hasLength(10));
    });

    test('a day it tells is waited for without a refusal', () async {
      addSteps(10);
      server
        ..today = today.addDays(-1)
        ..tellsToday = true;

      await service.importRange();

      expect(server.imports, hasLength(1));
      expect((await ledger()), hasLength(9));
    });
  });

  group('the first day', () {
    Future<HealthMetricSpan> span(HealthMetricRange range) =>
        service.span(range: range, kinds: {HealthMetricKind.steps});

    test('is as far back as the user chose', () async {
      expect(await span(HealthMetricRange.lastYear), (
        first: today.addDays(-364),
        last: today,
        limit: HealthMetricLimit.none,
      ));
    });

    test('is what the server takes from the account', () async {
      addSteps(300);
      server
        ..bulkImportAllowed = false
        ..detailDays = 60
        ..tellsToday = true;
      await settings.setRange(profile.id, HealthMetricRange.all);

      expect(await span(HealthMetricRange.all), (
        first: today.addDays(-60),
        last: today,
        limit: HealthMetricLimit.server,
      ));
      await service.importRange();
      expect((await ledger()).every((entry) => entry.error == null), isTrue);
      expect((await ledger()), hasLength(61));
    });

    test(
      'leaves a day of room when the server does not tell its own',
      () async {
        server
          ..bulkImportAllowed = false
          ..detailDays = null;

        final days = await span(HealthMetricRange.last90Days);

        expect(days.first, today.addDays(-29));
      },
    );

    test('is what the phone lets the app read', () async {
      phone.readableFrom[HealthMetricKind.steps] = today.addDays(-28);

      expect(await span(HealthMetricRange.all), (
        first: today.addDays(-28),
        last: today,
        limit: HealthMetricLimit.readableHistory,
      ));
      expect(
        (await span(HealthMetricRange.last30Days)).limit,
        HealthMetricLimit.none,
      );
    });
  });

  group('the preview', () {
    test('lists what the server does not have, window by window', () async {
      addSteps(2);
      await service.importRange();
      addSteps(40);
      const kinds = {HealthMetricKind.steps};
      final span = await service.span(
        range: HealthMetricRange.last90Days,
        kinds: kinds,
      );

      final first = await service.preview(span, kinds: kinds);
      final second = await service.preview(span, kinds: kinds, previous: first);

      expect(first.records, hasLength(29));
      expect(first.records.first.day, today.addDays(-2));
      expect(first.isComplete, isFalse);
      expect(second.records, hasLength(38));
      expect(second.first, today.addDays(-61));
      expect(server.imports, hasLength(1));
    });
  });

  group('a failure', () {
    test('a session without the app asks to sign in again', () async {
      addSteps(1);
      server.nextAnswers.add(
        FakeHealthImportServer.problem(
          403,
          'urn:endurain:error:app-identity-required',
        ),
      );

      await service.importRange();

      expect(
        service.status.value.error?.code,
        AppErrorCode.healthDataAppIdentityRequired,
      );
      expect(service.status.value.lastImportAt, isNull);
      expect(await ledger(), isEmpty);
    });

    test('one app too many does not keep the others back', () async {
      phone
        ..addWeight(today, 70)
        ..addWeight(today, 71, app: 'com.example.other');
      server.answersByApp['com.example.scale'] = FakeHealthImportServer.problem(
        409,
        'urn:endurain:error:health-data-source-limit',
      );

      await service.importRange();

      expect(
        service.status.value.error?.code,
        AppErrorCode.healthDataSourceLimit,
      );
      expect((await ledger()).single.key.originApp, 'com.example.other');
    });

    test('of an app keeps its days for the next import', () async {
      for (var ago = 0; ago < 90; ago++) {
        phone.addWeight(today.addDays(-ago), 70);
      }
      await settings.setRange(profile.id, HealthMetricRange.last90Days);
      server.answersByApp['com.example.scale'] = FakeHealthImportServer.problem(
        409,
        'urn:endurain:error:health-data-source-limit',
      );
      phone.beforeRead = () async {
        if (phone.reads.length == 3) service.cancelImport();
      };
      await service.importRange();
      server.answersByApp.clear();
      phone
        ..beforeRead = null
        ..reads.clear();

      await service.importRange();

      expect(phone.reads, hasLength(3));
      expect(await ledger(), hasLength(90));
    });

    test('after a part was taken remembers that part', () async {
      addSteps(30);
      server
        ..isInvalid = ((record) => record['date'] == '$today')
        // Refused as a whole, then the older days taken, then no more.
        ..answerAt[2] = http.Response('', 500);

      await service.importRange();

      expect(await ledger(), hasLength(29));
      expect(serverChanges, 1);
      expect(
        service.status.value.error?.code,
        AppErrorCode.healthDataImportFailed,
      );
    });

    test(
      'of the phone to remember still tells that the server changed',
      () async {
        addSteps(1);
        server.afterImport = () async {
          final db = await database.open();
          await db.execute('DROP TABLE $healthMetricDaysTable');
        };

        await service.importRange();

        expect(service.status.value.error, isNotNull);
        expect(serverChanges, 1);
      },
    );

    test('is not waited for once the import was stopped', () async {
      addSteps(30);
      server.nextAnswers.add(
        FakeHealthImportServer.problem(429, 'about:blank', retryAfter: 60),
      );
      final waiting = Completer<void>();
      wait = (_) {
        waiting.complete();
        return Completer<void>().future;
      };
      final running = service.importRange();
      await waiting.future;

      service.cancelImport();
      await running;

      expect(server.imports, hasLength(1));
      expect(service.status.value.isRunning, isFalse);
      expect(service.status.value.error, isNull);
      expect(service.status.value.lastImportAt, isNull);
    });

    test('waits as long as the server asks', () async {
      addSteps(1);
      server.nextAnswers.addAll([
        FakeHealthImportServer.problem(429, 'about:blank', retryAfter: 7),
        FakeHealthImportServer.problem(429, 'about:blank', retryAfter: 3),
      ]);

      await service.importRange();

      expect(waits, const [Duration(seconds: 7), Duration(seconds: 3)]);
      expect(await ledger(), hasLength(1));
    });

    test('leaves a long wait to a later import', () async {
      addSteps(1);
      server.nextAnswers.add(
        FakeHealthImportServer.problem(503, 'about:blank', retryAfter: 3600),
      );

      await service.importRange();

      expect(waits, isEmpty);
      expect(
        service.status.value.error?.code,
        AppErrorCode.healthDataImportFailed,
      );
    });

    test('of the phone is told, and cleared by the next import', () async {
      phone.readError = const AppException(AppErrorCode.healthReadFailed);
      await service.importRange();
      expect(service.status.value.error?.code, AppErrorCode.healthReadFailed);

      phone.readError = null;
      await service.importRange();
      expect(service.status.value.error, isNull);
    });
  });

  group('another account', () {
    test('stops a running import and gets none of its data', () async {
      addSteps(90);
      await settings.setRange(profile.id, HealthMetricRange.last90Days);
      phone.beforeRead = () async {
        if (phone.reads.length != 2) return;
        activeProfile = otherProfile;
        await service.refreshStatus();
      };

      await service.importRange();

      expect(phone.reads, hasLength(2));
      expect(server.imports, hasLength(1));
      final status = service.status.value;
      expect(status.isSetUp, isFalse);
      expect(status.isRunning, isFalse);
      expect(status.lastImportAt, isNull);
      expect(await repository.list('other', offset: 0, limit: 9), isEmpty);
    });

    test(
      'signed in between the read and the request is sent nothing',
      () async {
        addSteps(1);
        phone.beforeRead = () async {
          await AuthSessionStore(storage: SecureStorageService()).saveSession(
            origin: 'https://example.test',
            accessToken: 'access-2',
            refreshToken: 'refresh-2',
            sessionId: 'session-2',
            accountId: '43',
            expiresInSeconds: 3600,
          );
        };

        await service.importRange();

        expect(server.imports, isEmpty);
        expect(await ledger(), isEmpty);
        expect(service.status.value.error, isNotNull);
      },
    );
  });

  group('the automatic import', () {
    Future<void> turnOn() => settings.setAutoImportEnabled(profile.id, true);

    test('reads the last seven days', () async {
      await turnOn();
      addSteps(20);

      expect(await service.importRecent(), isTrue);

      expect(phone.reads.single, (first: today.addDays(-6), last: today));
      expect(await ledger(), hasLength(7));
    });

    test('asks the server nothing when nothing changed', () async {
      await turnOn();
      addSteps(1);
      await service.importRecent();
      final requests = server.imports.length;

      expect(await service.importRecent(), isTrue);

      expect(server.imports, hasLength(requests));
    });

    test('tells a failure', () async {
      await turnOn();
      phone.readError = const AppException(AppErrorCode.healthReadFailed);

      expect(await service.importRecent(), isFalse);
    });

    test('begins with the readable days of each kind', () async {
      await turnOn();
      addSteps(7);
      phone
        ..addWeight(today.addDays(-6), 70)
        ..addWeight(today, 71)
        ..readableFrom[HealthMetricKind.weight] = today.addDays(-2)
        ..readableFrom[HealthMetricKind.sleep] = today.addDays(1);

      await service.importRecent();

      expect(phone.reads, [
        (first: today.addDays(-6), last: today),
        (first: today.addDays(-2), last: today),
      ]);
      final sent = (await ledger()).map((entry) => entry.kind).toList();
      expect(sent.where((kind) => kind == HealthMetricKind.steps).length, 7);
      expect(sent.where((kind) => kind == HealthMetricKind.weight).length, 1);
    });

    test('is not made for an account that signed in meanwhile', () async {
      await turnOn();
      addSteps(1);
      // Between the look at the settings and the import itself.
      phone.beforeAccess = () => activeProfile = otherProfile;

      expect(await service.importRecent(), isTrue);

      expect(phone.reads, isEmpty);
      expect(server.imports, isEmpty);
    });

    test('is off when it does not apply', () async {
      expect(await service.importRecent(), isNull, reason: 'switched off');
      await turnOn();
      sdkStatus = HealthSdkStatus.needsProviderInstall;
      expect(await service.importRecent(), isNull, reason: 'no provider');
      sdkStatus = HealthSdkStatus.available;
      phone.accessNow = (
        readable: {HealthMetricKind.water},
        needsRequest: true,
      );
      expect(await service.importRecent(), isNull, reason: 'not allowed');
      phone.accessNow = (readable: null, needsRequest: false);
      await settings.setKinds(profile.id, {});
      expect(await service.importRecent(), isNull, reason: 'nothing chosen');
      activeProfile = null;
      expect(await service.importRecent(), isNull, reason: 'signed out');
      expect(phone.reads, isEmpty);
    });

    test('leaves the days to an import already running', () async {
      await turnOn();
      addSteps(1);
      final reading = Completer<void>();
      final canGoOn = Completer<void>();
      phone.beforeRead = () {
        reading.complete();
        return canGoOn.future;
      };
      final running = service.importRange();
      await reading.future;

      expect(await service.importRecent(), isTrue);
      await service.importRange();
      canGoOn.complete();
      await running;

      expect(phone.reads, hasLength(1));
    });
  });

  group('the status', () {
    test('tells whether the import was set up, per account', () async {
      expect(service.status.value.isSupported, isTrue);
      expect(service.status.value.isSetUp, isTrue);
      expect(phone.accessRequests, 1);

      activeProfile = otherProfile;
      await service.refreshStatus();
      expect(service.status.value.isSetUp, isFalse);

      activeProfile = null;
      await service.refreshStatus();
      expect(service.status.value.isSupported, isFalse);
    });

    test('is that of the account signed in last', () async {
      final asked = Completer<void>();
      final answer = Completer<HealthSdkStatus>();
      readSdkStatus = () {
        asked.complete();
        return answer.future;
      };
      final first = service.refreshStatus();
      await asked.future;
      readSdkStatus = null;
      activeProfile = otherProfile;
      final second = service.refreshStatus();
      answer.complete(HealthSdkStatus.available);
      await Future.wait([first, second]);

      expect(service.status.value.isSetUp, isFalse);
    });

    test('is not set up while iOS has yet to ask for access', () async {
      // The app was installed again; its keychain still remembers the setup.
      phone.accessNow = (readable: null, needsRequest: true);
      await settings.setAutoImportEnabled(profile.id, true);

      await service.refreshStatus();

      expect(service.status.value.isSetUp, isFalse);
      expect(await service.importRecent(), isNull);
      expect(phone.reads, isEmpty);

      // Health Connect tells what is allowed; the user may keep some off.
      phone.accessNow = (
        readable: {HealthMetricKind.steps},
        needsRequest: true,
      );
      await service.refreshStatus();
      expect(service.status.value.isSetUp, isTrue);
    });

    test('is unsupported without health data on the device', () async {
      sdkStatus = HealthSdkStatus.unsupported;
      await service.refreshStatus();
      expect(service.status.value.isSupported, isFalse);

      sdkStatus = HealthSdkStatus.available;
      final disabled = await makeService(enabled: false);
      await disabled.refreshStatus();
      expect(disabled.status.value.isSupported, isFalse);
      expect(await disabled.importRecent(), isNull);
    });
  });

  group('deleting the local data', () {
    test('waits for the import and forgets all', () async {
      addSteps(1);
      await settings.setAutoImportEnabled(profile.id, true);
      final reading = Completer<void>();
      final canGoOn = Completer<void>();
      phone.beforeRead = () {
        reading.complete();
        return canGoOn.future;
      };
      final running = service.importRange();
      await reading.future;

      var isDeleted = false;
      final deleting = service.deleteLocalData().then((_) => isDeleted = true);
      await pumpEventQueue();
      expect(isDeleted, isFalse);
      canGoOn.complete();
      await running;
      await deleting;

      expect(await ledger(), isEmpty);
      expect((await repository.syncState(profile.id)).lastImportAt, isNull);
      expect(await settings.isSetUp(profile.id), isFalse);
      expect(await settings.isAutoImportEnabled(profile.id), isFalse);
      expect(service.status.value.isSetUp, isFalse);
    });

    test('waits for an import in the background too', () async {
      addSteps(1);
      await settings.setAutoImportEnabled(profile.id, true);
      final background = await makeService();
      final reading = Completer<void>();
      final canGoOn = Completer<void>();
      phone.beforeRead = () {
        reading.complete();
        return canGoOn.future;
      };
      final running = background.importRecent();
      await reading.future;

      final deleting = service.deleteLocalData();
      await pumpEventQueue();
      canGoOn.complete();
      await running;
      await deleting;

      expect(await ledger(), isEmpty);
      expect((await repository.syncState(profile.id)).lastImportAt, isNull);
    });
  });

  test('an old server is not sent anything', () async {
    addSteps(1);
    final sender = HealthMetricSender(
      apiClient: testServerApiClient((_) async => http.Response('', 500)),
      endpoints: ApiEndpoints.defaults,
      ensureServerSupported: () =>
          throw const AppException(AppErrorCode.serverVersionUnsupported),
    );

    await expectLater(
      sender.days(profile, today: today),
      throwsA(
        isA<AppException>().having(
          (error) => error.code,
          'code',
          AppErrorCode.serverVersionUnsupported,
        ),
      ),
    );
  });
}
