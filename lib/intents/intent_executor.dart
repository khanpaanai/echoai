import 'package:flutter/services.dart';
import '../models/intent_result.dart';
import '../services/permission_service.dart';
import 'intent_registry.dart';

class IntentExecutor {
  final PermissionService _permissions;

  IntentExecutor(this._permissions);

  Future<IntentResult> execute(
    IntentDefinition definition,
    Map<String, dynamic> params,
  ) async {
    // Check permissions
    final permResult = await _permissions.ensureForIntent(definition.id);
    if (!permResult.granted) {
      return IntentResult.permissionDenied(permResult.deniedPermission ?? 'Unknown');
    }

    // Validate required params
    for (final p in definition.params.where((p) => p.required)) {
      if (!params.containsKey(p.name) || params[p.name] == null) {
        return IntentResult.missingParam(p.name);
      }
    }

    // Execute
    try {
      return await definition.executor(params);
    } on PlatformException catch (e) {
      return IntentResult.error('Platform error: ${e.message}');
    } catch (e) {
      return IntentResult.error(e.toString());
    }
  }
}
