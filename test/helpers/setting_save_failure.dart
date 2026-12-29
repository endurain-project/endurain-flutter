import 'package:endurain/core/models/app_exception.dart';
import 'package:flutter_test/flutter_test.dart';

/// Matches the error a settings controller throws when a choice could not be
/// saved.
final Matcher throwsSettingSaveFailed = throwsA(
  isA<AppException>().having(
    (error) => error.code,
    'code',
    AppErrorCode.settingSaveFailed,
  ),
);
