import 'package:endurain/core/config/api_endpoints.dart';
import 'package:endurain/core/constants/api_constants.dart';

/// Where an activity file is uploaded to and where the job of an upload is
/// read.
class ActivityUploadConfig {
  const ActivityUploadConfig({
    required this.endpoint,
    required this.fieldName,
    this.ingestionJobPath = _defaultJobPath,
    this.isJobPath = _defaultIsJobPath,
  });

  static String _defaultJobPath(String jobId) =>
      ApiEndpoints.defaults.jobEndpoint(jobId);

  static bool _defaultIsJobPath(String path) =>
      ApiEndpoints.defaults.isJobPath(path);

  /// Build from [ApiEndpoints] so a custom `AppConfig.apiBasePath` is
  /// reflected in the upload endpoint path.
  factory ActivityUploadConfig.fromEndpoints(ApiEndpoints endpoints) {
    return ActivityUploadConfig(
      endpoint: endpoints.activityUploadEndpoint,
      fieldName: ApiConstants.activityUploadFieldName,
      ingestionJobPath: endpoints.jobEndpoint,
      isJobPath: endpoints.isJobPath,
    );
  }

  final String endpoint;
  final String fieldName;

  /// Builds the path of a job (`GET /jobs/{job_id}`) from its id.
  final String Function(String jobId) ingestionJobPath;

  /// Whether a server-supplied `Content-Location` is a job path this client
  /// may poll with its bearer token.
  final bool Function(String path) isJobPath;

  String ingestionJobEndpoint(String jobId) => ingestionJobPath(jobId);

  /// The [endpoint] with the app that recorded the activity of [request], when
  /// it names one, as its query.
  String endpointFor(ActivityUploadRequest request) {
    final app = request.originApp;
    if (app == null) return endpoint;
    return Uri(
      path: endpoint,
      queryParameters: {
        ApiConstants.originAppParameter: app,
        ApiConstants.originNameParameter: ?request.originName,
      },
    ).toString();
  }

  bool get isConfigured {
    return endpoint.trim().isNotEmpty && fieldName.trim().isNotEmpty;
  }
}

/// One activity file upload and the profile it must be sent as.
class ActivityUploadRequest {
  const ActivityUploadRequest({
    required this.filePath,
    this.idempotencyKey,
    this.expectedOrigin,
    this.expectedProfileId,
    this.originApp,
    this.originName,
  });

  final String filePath;

  /// Stable key sent with the upload so the server can de-duplicate retried
  /// uploads of the same activity. Typically the local activity id.
  final String? idempotencyKey;
  final String? expectedOrigin;
  final String? expectedProfileId;

  /// The id and the name of the app that recorded the activity, when it is not
  /// Endurain. The server refuses a name without an id.
  final String? originApp;
  final String? originName;
}
