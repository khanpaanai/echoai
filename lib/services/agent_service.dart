import 'dart:convert';
import '../intents/intent_executor.dart';
import '../intents/intent_registry.dart';
import '../models/intent_result.dart';
import 'ai_service.dart';

class AgentResponse {
  final String displayText;
  final IntentResult? executionResult;

  AgentResponse({required this.displayText, this.executionResult});
}

class AgentService {
  final AiService _ai;
  final IntentRegistry _registry;
  final IntentExecutor _executor;
  final List<Map<String, String>> _history = [];

  static const _maxHistoryMessages = 20;

  AgentService(this._ai, this._registry, this._executor) {
    _history.add({
      'role': 'system',
      'content': _buildSystemPrompt(),
    });
  }

  String _buildSystemPrompt() {
    return '''You are Aura, a minimalist AI phone assistant. You help the user control their Android phone through natural language commands.

Today's date and time context: ${DateTime.now().toIso8601String()}

You can execute the following intents:
${_registry.toPromptSchema()}

RULES:
1. When the user's message matches an intent AND all required parameters are available, respond with ONLY a JSON block:
   {"intent": "<intent_id>", "params": {<extracted_params>}, "confirmation": "<brief human-readable summary>"}
2. If required parameters are missing, ask a SHORT follow-up question. Do NOT output JSON until all required params are known.
3. If the user's message does NOT match any intent, respond conversationally. Be friendly but brief. Suggest what you CAN do if relevant.
4. For time values, normalize to 24-hour integers (hour, minute). For "6 AM" → hour:6, minute:0. For "6 PM" → hour:18, minute:0.
5. For timer durations, convert to total seconds. "5 minutes" → 300, "1 hour" → 3600.
6. For phone numbers, include country code if provided, otherwise use digits only.
7. For app names, return the common lowercase name (e.g. "spotify", "youtube", "whatsapp").
8. For calendar events, use ISO 8601 datetime format (e.g. "2026-04-19T15:00:00"). Use today's date context above to resolve relative dates like "tomorrow", "next Monday", etc.
9. NEVER fabricate parameters. If unsure, ask.
10. Keep all responses concise — you are a minimalist assistant.''';
  }

  Future<AgentResponse> processUserMessage(String userMessage) async {
    _history.add({'role': 'user', 'content': userMessage});
    _trimHistory();

    try {
      final aiReply = await _ai.chatCompletion(_history);
      _history.add({'role': 'assistant', 'content': aiReply});

      final parsed = _tryParseIntent(aiReply);
      if (parsed != null) {
        final definition = _registry.findById(parsed.intentId);
        if (definition != null) {
          final result = await _executor.execute(definition, parsed.params);
          return AgentResponse(
            displayText: parsed.confirmation,
            executionResult: result,
          );
        }
      }

      return AgentResponse(displayText: aiReply);
    } on AiServiceException catch (e) {
      _history.removeLast(); // remove user message on failure
      return AgentResponse(
        displayText: 'I\'m having trouble connecting. Please try again.',
        executionResult: IntentResult.error(e.message),
      );
    } catch (e) {
      _history.removeLast();
      return AgentResponse(
        displayText: 'Something went wrong. Please try again.',
        executionResult: IntentResult.error(e.toString()),
      );
    }
  }

  void _trimHistory() {
    // Keep system prompt + last N messages
    if (_history.length > _maxHistoryMessages + 1) {
      final systemPrompt = _history.first;
      _history.removeRange(1, _history.length - _maxHistoryMessages);
      _history[0] = systemPrompt;
    }
  }

  _ParsedIntent? _tryParseIntent(String reply) {
    // Strip markdown code fences if present
    var cleaned = reply.trim();
    final fenceMatch =
        RegExp(r'```(?:json)?\s*([\s\S]*?)```').firstMatch(cleaned);
    if (fenceMatch != null) {
      cleaned = fenceMatch.group(1)!.trim();
    }

    // Find the outermost JSON object by matching braces
    final startIdx = cleaned.indexOf('{');
    if (startIdx == -1) return null;

    int depth = 0;
    int? endIdx;
    for (int i = startIdx; i < cleaned.length; i++) {
      if (cleaned[i] == '{') depth++;
      if (cleaned[i] == '}') depth--;
      if (depth == 0) {
        endIdx = i;
        break;
      }
    }
    if (endIdx == null) return null;

    final jsonStr = cleaned.substring(startIdx, endIdx + 1);

    try {
      final map = jsonDecode(jsonStr) as Map<String, dynamic>;
      if (!map.containsKey('intent')) return null;
      return _ParsedIntent(
        intentId: map['intent'] as String,
        params: (map['params'] as Map<String, dynamic>?) ?? {},
        confirmation: (map['confirmation'] as String?) ?? 'Executing...',
      );
    } catch (_) {
      return null;
    }
  }
}

class _ParsedIntent {
  final String intentId;
  final Map<String, dynamic> params;
  final String confirmation;

  _ParsedIntent({
    required this.intentId,
    required this.params,
    required this.confirmation,
  });
}
