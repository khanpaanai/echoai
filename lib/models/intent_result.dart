class IntentResult {
  final bool success;
  final String message;
  final String? errorDetail;

  const IntentResult({
    required this.success,
    required this.message,
    this.errorDetail,
  });

  factory IntentResult.ok(String message) =>
      IntentResult(success: true, message: message);

  factory IntentResult.permissionDenied(String permission) => IntentResult(
        success: false,
        message: 'Permission required: $permission',
        errorDetail: 'Please grant the permission in Settings.',
      );

  factory IntentResult.missingParam(String param) => IntentResult(
        success: false,
        message: 'Missing required parameter: $param',
      );

  factory IntentResult.error(String detail) => IntentResult(
        success: false,
        message: 'Action failed',
        errorDetail: detail,
      );
}
