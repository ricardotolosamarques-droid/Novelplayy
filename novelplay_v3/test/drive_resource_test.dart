import 'package:flutter_test/flutter_test.dart';
import '../lib/drive_resource.dart';

void main() {
  group('DriveResourceRequest', () {
    test('uses the official Drive v3 media endpoint', () {
      final uri = DriveResourceRequest.mediaUri('file_123');

      expect(uri.scheme, 'https');
      expect(uri.host, 'www.googleapis.com');
      expect(uri.path, '/drive/v3/files/file_123');
      expect(uri.queryParameters, {'alt': 'media'});
    });

    test('adds OAuth and resource-key headers for a private file', () {
      final headers = DriveResourceRequest.headers(
        fileId: 'file_123',
        accessToken: 'test-access-token',
        resourceKey: 'resource-key',
      );

      expect(headers, {
        'Authorization': 'Bearer test-access-token',
        'X-Goog-Drive-Resource-Keys': 'file_123/resource-key',
      });
    });

    test('omits empty optional headers', () {
      expect(
        DriveResourceRequest.headers(
          fileId: 'file_123',
          accessToken: '',
          resourceKey: '',
        ),
        isEmpty,
      );
    });
  });
}
