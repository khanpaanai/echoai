import 'package:permission_handler/permission_handler.dart';

class PermResult {
  final bool granted;
  final String? deniedPermission;

  const PermResult._(this.granted, this.deniedPermission);

  factory PermResult.ok() => const PermResult._(true, null);
  factory PermResult.denied(String perm) => PermResult._(false, perm);
}

class PermissionService {
  static const _intentPermissions = <String, List<Permission>>{
    'phone_call': [Permission.phone],
    'send_sms': [Permission.sms],
    'capture_photo': [Permission.camera],
    'create_event': [Permission.calendarFullAccess],
  };

  Future<PermResult> ensureForIntent(String intentId) async {
    final needed = _intentPermissions[intentId];
    if (needed == null || needed.isEmpty) return PermResult.ok();

    for (final perm in needed) {
      final status = await perm.request();
      if (!status.isGranted) {
        return PermResult.denied(perm.toString());
      }
    }
    return PermResult.ok();
  }
}
