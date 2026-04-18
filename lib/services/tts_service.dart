import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:audioplayers/audioplayers.dart';
import 'package:path_provider/path_provider.dart';

class TtsService {
  static const _apiKey = 'sk_ec72b49f6c17e6ae6e743668a1f79364a266880857a5430c';
  // River - Relaxed, Neutral, Informative (premade, free tier)
  static const _voiceId = 'SAz9YHcvj6GT2YYXdXww';
  static const _baseUrl = 'https://api.elevenlabs.io/v1/text-to-speech';

  final AudioPlayer _player = AudioPlayer();
  bool _isSpeaking = false;

  bool get isSpeaking => _isSpeaking;

  Future<void> init() async {
    _player.onPlayerComplete.listen((_) {
      _isSpeaking = false;
      debugPrint('[Aura TTS] Playback complete');
    });
    _player.onPlayerStateChanged.listen((state) {
      debugPrint('[Aura TTS] Player state: $state');
    });
    debugPrint('[Aura TTS] Initialized with ElevenLabs (River voice)');
  }

  Future<void> speak(String text) async {
    if (text.trim().isEmpty) return;

    final truncated = text.length > 500 ? text.substring(0, 500) : text;
    debugPrint('[Aura TTS] Speaking: "${truncated.substring(0, truncated.length > 50 ? 50 : truncated.length)}..."');

    try {
      _isSpeaking = true;

      final response = await http.post(
        Uri.parse('$_baseUrl/$_voiceId'),
        headers: {
          'xi-api-key': _apiKey,
          'Content-Type': 'application/json',
          'Accept': 'audio/mpeg',
        },
        body: jsonEncode({
          'text': truncated,
          'model_id': 'eleven_multilingual_v2',
          'voice_settings': {
            'stability': 0.5,
            'similarity_boost': 0.75,
          },
        }),
      ).timeout(const Duration(seconds: 20));

      if (response.statusCode != 200) {
        debugPrint('[Aura TTS] API error ${response.statusCode}: ${response.body}');
        _isSpeaking = false;
        return;
      }

      // Save to temp file and play
      final dir = await getTemporaryDirectory();
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final file = File('${dir.path}/aura_tts_$timestamp.mp3');
      await file.writeAsBytes(response.bodyBytes);
      debugPrint('[Aura TTS] Audio saved: ${response.bodyBytes.length} bytes');

      await _player.setSource(DeviceFileSource(file.path));
      await _player.resume();
      debugPrint('[Aura TTS] Playback started');
    } catch (e) {
      debugPrint('[Aura TTS] Error: $e');
      _isSpeaking = false;
    }
  }

  Future<void> stop() async {
    await _player.stop();
    _isSpeaking = false;
  }

  void dispose() {
    _player.dispose();
  }
}
