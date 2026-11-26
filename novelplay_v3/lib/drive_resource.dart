/// Builds authenticated read-only requests for Google Drive file content.
class DriveResourceRequest {
  const DriveResourceRequest._();

  static Uri mediaUri(String fileId) => Uri.https(
        'www.googleapis.com',
        '/drive/v3/files/$fileId',
        const <String, String>{'alt': 'media'},
      );

  static Map<String, String> headers({
    required String fileId,
    String? accessToken,
    String? resourceKey,
  }) =>
      <String, String>{
        if (accessToken != null && accessToken.isNotEmpty)
          'Authorization': 'Bearer $accessToken',
        if (resourceKey != null && resourceKey.isNotEmpty)
          'X-Goog-Drive-Resource-Keys': '$fileId/$resourceKey',
      };
}
