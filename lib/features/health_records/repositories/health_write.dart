import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/core/network/api_response.dart';
import 'package:endurain/features/health_records/repositories/health_records_changes.dart';

/// Runs [write], a change of the user's health records, and tells [changes]
/// once it is done. Says why the server refused it: [conflict] when it clashes
/// with another record, and [AppErrorCode.healthEntryChanged] when what is
/// changed is not what the server has any more. Anything else stays as it is.
Future<void> sendHealthWrite(
  HealthRecordsChanges changes,
  Future<void> Function() write, {
  AppErrorCode conflict = AppErrorCode.healthEntryExists,
}) async {
  try {
    await write();
  } on AppException catch (error) {
    if (error.code != AppErrorCode.healthRecordsSaveFailed) rethrow;
    final code = switch (error.statusCode) {
      400 || 422 => AppErrorCode.healthEntryInvalid,
      // Gone, or a newer version than the one it was made from.
      404 || 412 => AppErrorCode.healthEntryChanged,
      409 when error.problemType == ApiResponse.conflictType => conflict,
      _ => null,
    };
    if (code == null) rethrow;
    throw AppException(
      code,
      cause: error,
      statusCode: error.statusCode,
      problemType: error.problemType,
    );
  }
  changes.announce();
}

/// The entity tag of [version], which the server compares a change with.
String healthEntityTag(int version) => '"$version"';
