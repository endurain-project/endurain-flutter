import 'package:endurain/features/activity/services/activity_upload_service.dart';
import 'package:http/http.dart' as http;

/// The server's answer to an upload: a `202`, its only success, names the job
/// that [succeededUploadJob] reads. Any other [status] has an empty body.
http.Response uploadResponse(
  int status, {
  Map<String, String> headers = const {},
}) => http.Response(
  status == 202 ? '{"id": "job-1"}' : '',
  status,
  headers: headers,
);

/// A job read that finds the upload stored, naming no activity.
Future<IngestionJobRead> succeededUploadJob(
  String endpoint, {
  String? expectedOrigin,
  String? expectedProfileId,
}) async => (
  job: <String, dynamic>{'id': 'job-1', 'status': 'succeeded'},
  retryAfter: null,
);

/// Reads the job at once instead of waiting for the server to finish it.
final IngestionPollPolicy immediatePollPolicy = IngestionPollPolicy(
  delay: (_, _) async {},
);
