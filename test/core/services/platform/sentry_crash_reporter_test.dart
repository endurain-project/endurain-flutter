import 'dart:convert';

import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/core/services/platform/sentry_crash_reporter.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sentry/sentry.dart';

void main() {
  group('SentryCrashReporter.scrubEvent', () {
    final reporter = SentryCrashReporter();

    Future<SentryEvent> scrub(SentryEvent event) async {
      final result = await reporter.scrubEvent(event, Hint());
      return result!;
    }

    /// The event the SDK would transmit for [error].
    Future<Map<String, dynamic>> sent(Object error) async {
      final transport = _RecordingTransport();
      final options = SentryOptions(dsn: 'https://key@example.test/1')
        ..beforeSend = reporter.scrubEvent
        ..transport = transport;
      await SentryClient(options)
          .captureException(error, stackTrace: StackTrace.current);
      final item = transport.envelopes.single.items.first;
      return jsonDecode(utf8.decode(await item.dataFactory()))
          as Map<String, dynamic>;
    }

    test('sends the error codes in place of the error text', () async {
      final event = await sent(
        const AppException(
          AppErrorCode.tokenExchangeFailed,
          details: 'User jane_doe is inactive',
          statusCode: 403,
          cause: FormatException('Unexpected', '<p>Welcome Jane Doe</p>'),
        ),
      );

      final exception = _onlyException(event);
      expect(exception['type'], 'AppException');
      expect(
        exception['value'],
        'code: tokenExchangeFailed, status: 403, cause: FormatException',
      );
      expect(exception['stacktrace'], isNotNull);
      expect(jsonEncode(event), isNot(contains('jane_doe')));
      expect(jsonEncode(event), isNot(contains('Jane Doe')));
    });

    test('sends only the type of an error without codes', () async {
      final event = await sent(const FormatException('Welcome Jane Doe'));

      final exception = _onlyException(event);
      expect(exception['type'], 'FormatException');
      expect(exception, isNot(contains('value')));
      expect(jsonEncode(event), isNot(contains('Jane Doe')));
    });

    test('sends the code of a platform error', () async {
      final event = await sent(
        PlatformException(code: 'store_write_failed', message: 'Morning run'),
      );

      expect(_onlyException(event)['value'], 'code: store_write_failed');
      expect(jsonEncode(event), isNot(contains('Morning run')));
    });

    test('drops messages and redacts tags', () async {
      final event = SentryEvent(
        exceptions: [SentryException(type: 'E', value: 'User jane_doe')],
        message: SentryMessage(
          'password=hunter2',
          template: 'Bearer abc.def',
          params: ['x'],
        ),
        tags: {'source': 'secret=shh'},
      );

      final scrubbed = await scrub(event);

      expect(scrubbed.exceptions!.single.value, isNull);
      expect(scrubbed.message, isNull);
      expect(scrubbed.tags!['source'], isNot(contains('shh')));
    });

    test('drops request, user, extras and breadcrumbs', () async {
      final event = SentryEvent(
        request: SentryRequest(url: 'https://example.test/?token=abc'),
        user: SentryUser(id: '1', email: 'a@b.c'),
        breadcrumbs: [Breadcrumb(message: 'secret')],
        // ignore: deprecated_member_use
        extra: {'k': 'v'},
      );

      final scrubbed = await scrub(event);

      expect(scrubbed.request, isNull);
      expect(scrubbed.user, isNull);
      expect(scrubbed.breadcrumbs, isNull);
      // ignore: deprecated_member_use
      expect(scrubbed.extra, isNull);
    });

    test('keeps only allow-listed contexts', () async {
      final event = SentryEvent(
        contexts: Contexts()
          ..['device'] = SentryDevice(name: 'phone')
          ..['os'] = SentryOperatingSystem(name: 'iOS')
          ..['culture'] = SentryCulture(locale: 'en')
          ..['custom'] = {'a': 1},
      );

      final scrubbed = await scrub(event);

      expect(scrubbed.contexts.keys, containsAll(['device', 'os']));
      expect(scrubbed.contexts.keys, isNot(contains('culture')));
      expect(scrubbed.contexts.keys, isNot(contains('custom')));
    });
  });
}

Map<String, dynamic> _onlyException(Map<String, dynamic> event) {
  final exception = event['exception'] as Map<String, dynamic>;
  return (exception['values'] as List<dynamic>).single as Map<String, dynamic>;
}

class _RecordingTransport implements Transport {
  final List<SentryEnvelope> envelopes = [];

  @override
  Future<SentryId?> send(SentryEnvelope envelope) async {
    envelopes.add(envelope);
    return envelope.header.eventId;
  }
}
