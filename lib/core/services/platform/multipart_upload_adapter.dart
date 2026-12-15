import 'package:endurain/core/network/redirect_policy_client.dart';
import 'package:http/http.dart' as http;

abstract class MultipartUploadAdapter {
  /// Uploads [filePath] as the multipart field [fieldName]; completing
  /// [abortTrigger] aborts the upload, before or after the response headers.
  /// [onProgress] is called each time another part of the file is sent.
  Future<http.StreamedResponse> uploadFile({
    required Uri url,
    required Map<String, String> headers,
    required String filePath,
    required String fieldName,
    Future<void>? abortTrigger,
    void Function()? onProgress,
  });
}

class HttpMultipartUploadAdapter implements MultipartUploadAdapter {
  HttpMultipartUploadAdapter({http.Client? httpClient})
    : _client = RedirectPolicyClient(httpClient ?? http.Client());

  /// Long-lived: the returned [http.StreamedResponse] is read by the caller
  /// after this method returns, so the client must outlive the call. One
  /// instance is held for the app's lifetime rather than one per upload.
  final http.Client _client;

  @override
  Future<http.StreamedResponse> uploadFile({
    required Uri url,
    required Map<String, String> headers,
    required String filePath,
    required String fieldName,
    Future<void>? abortTrigger,
    void Function()? onProgress,
  }) async {
    final request = http.AbortableMultipartRequest(
      'POST',
      url,
      abortTrigger: abortTrigger,
    );
    request.headers.addAll(headers);
    final file = await http.MultipartFile.fromPath(fieldName, filePath);
    // The file is read as the connection takes it, so each chunk read is a
    // chunk the upload moved forward.
    request.files.add(
      http.MultipartFile(
        fieldName,
        file.finalize().map((chunk) {
          onProgress?.call();
          return chunk;
        }),
        file.length,
        filename: file.filename,
        contentType: file.contentType,
      ),
    );

    // Sent through the redirect policy rather than `request.send()`, which uses
    // a bare client that would auto-follow a redirect and re-send the bearer
    // token. A multipart body cannot be replayed, so the policy returns the
    // redirect response unfollowed and the upload fails visibly instead of
    // shipping the token (and the file) to whatever the server pointed at.
    return _client.send(request);
  }
}
