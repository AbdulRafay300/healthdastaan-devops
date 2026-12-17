class ApplicationSessionResponse {
  const ApplicationSessionResponse._(this.token, this.status);

  final String token;
  final String status;

  static ApplicationSessionResponse? fromOtp(Map<String, dynamic>? json) {
    if (json?['userId'] is! String || json?['message'] is! String) return null;
    return _parse(json);
  }

  static ApplicationSessionResponse? fromLogin(int? status, Object? body) {
    if (status != 403 ||
        body is! Map<String, dynamic> ||
        body['statusCode'] != 403) {
      return null;
    }
    final expected = switch (body['errorCode']) {
      'PRACTITIONER_NOT_APPROVED' => 'pending',
      'PRACTITIONER_REJECTED' => 'rejected',
      _ => null,
    };
    return expected != null && body['practitionerStatus'] == expected
        ? _parse(body)
        : null;
  }

  static ApplicationSessionResponse? _parse(Map<String, dynamic>? json) {
    final token = json?['applicationToken'];
    final status = json?['practitionerStatus'];
    if (token is! String ||
        token.isEmpty ||
        status is! String ||
        json!.containsKey('accessToken') ||
        json.containsKey('refreshToken')) {
      return null;
    }
    return ApplicationSessionResponse._(token, status);
  }
}
