import 'dart:convert';
import 'package:http/http.dart' as http;

class AiService {
  static const _baseUrl = 'https://api.synthetic.new/openai/v1';
  static const _model = 'hf:zai-org/GLM-5.1';
  static const _apiKey = 'syn_c24a1f16bc7a1410cb332a7a88233c75';

  Future<String> chatCompletion(List<Map<String, String>> messages) async {
    final response = await http
        .post(
          Uri.parse('$_baseUrl/chat/completions'),
          headers: {
            'Authorization': 'Bearer $_apiKey',
            'Content-Type': 'application/json',
          },
          body: jsonEncode({
            'model': _model,
            'messages': messages,
            'temperature': 0.3,
            'max_tokens': 1024,
          }),
        )
        .timeout(const Duration(seconds: 30));

    if (response.statusCode != 200) {
      throw AiServiceException(
        'API error ${response.statusCode}: ${response.body}',
      );
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final choices = data['choices'] as List<dynamic>;
    if (choices.isEmpty) {
      throw AiServiceException('Empty response from AI');
    }

    final message = choices[0]['message'] as Map<String, dynamic>;
    return message['content'] as String? ?? '';
  }
}

class AiServiceException implements Exception {
  final String message;
  AiServiceException(this.message);

  @override
  String toString() => 'AiServiceException: $message';
}
