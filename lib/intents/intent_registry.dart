import '../models/intent_result.dart';
import 'param_types.dart';

class IntentParam {
  final String name;
  final String description;
  final ParamType type;
  final bool required;
  final String? exampleValue;

  const IntentParam({
    required this.name,
    required this.description,
    required this.type,
    this.required = true,
    this.exampleValue,
  });
}

class IntentDefinition {
  final String id;
  final String name;
  final String description;
  final List<String> triggerExamples;
  final List<IntentParam> params;
  final Future<IntentResult> Function(Map<String, dynamic> params) executor;

  const IntentDefinition({
    required this.id,
    required this.name,
    required this.description,
    required this.triggerExamples,
    required this.params,
    required this.executor,
  });
}

class IntentRegistry {
  final List<IntentDefinition> _intents = [];

  void register(IntentDefinition intent) => _intents.add(intent);

  List<IntentDefinition> get all => List.unmodifiable(_intents);

  IntentDefinition? findById(String id) {
    for (final intent in _intents) {
      if (intent.id == id) return intent;
    }
    return null;
  }

  String toPromptSchema() {
    final buffer = StringBuffer();
    for (final intent in _intents) {
      buffer.writeln('INTENT: ${intent.id}');
      buffer.writeln('  Description: ${intent.description}');
      buffer.writeln('  Examples: ${intent.triggerExamples.join(", ")}');
      buffer.writeln('  Parameters:');
      for (final p in intent.params) {
        final req = p.required ? 'REQUIRED' : 'optional';
        buffer.writeln(
            '    - ${p.name} (${p.type.name}, $req): ${p.description}');
        if (p.exampleValue != null) {
          buffer.writeln('      Example: ${p.exampleValue}');
        }
      }
      buffer.writeln();
    }
    return buffer.toString();
  }
}
