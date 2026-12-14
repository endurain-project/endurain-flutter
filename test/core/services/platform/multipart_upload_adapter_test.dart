import 'dart:io';

import 'package:endurain/core/services/platform/multipart_upload_adapter.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  test('reports progress as the file is sent', () async {
    final directory = await Directory.systemTemp.createTemp('upload_test_');
    addTearDown(() => directory.delete(recursive: true));
    final file = File('${directory.path}${Platform.pathSeparator}a.gpx');
    await file.writeAsBytes(List<int>.filled(256 * 1024, 7));
    var sentBytes = 0;
    var progressAtResponse = 0;
    var progress = 0;
    final adapter = HttpMultipartUploadAdapter(
      httpClient: MockClient.streaming((request, body) async {
        await for (final chunk in body) {
          sentBytes += chunk.length;
        }
        progressAtResponse = progress;
        return http.StreamedResponse(const Stream.empty(), 201);
      }),
    );

    final response = await adapter.uploadFile(
      url: Uri.parse('https://example.test/upload'),
      headers: const {},
      filePath: file.path,
      fieldName: 'file',
      onProgress: () => progress++,
    );

    expect(response.statusCode, 201);
    expect(sentBytes, greaterThan(256 * 1024));
    expect(progressAtResponse, greaterThan(1));
  });
}
