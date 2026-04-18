import 'package:flutter/foundation.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:speech_to_text/speech_to_text.dart';
import '../models/chat_message.dart';
import '../services/agent_service.dart';
import '../services/tts_service.dart';

enum AiState { idle, thinking, executing, listening }

class ChatNotifier extends ChangeNotifier {
  final AgentService _agent;
  final TtsService _tts;
  final SpeechToText _stt = SpeechToText();
  final List<ChatMessage> _messages = [];
  AiState _aiState = AiState.idle;
  String _liveTranscript = '';
  bool _sttAvailable = false;
  bool _sttInitialized = false;
  bool _sendingFromVoice = false; // guard against double send

  ChatNotifier(this._agent, this._tts);

  List<ChatMessage> get messages => List.unmodifiable(_messages);
  AiState get aiState => _aiState;
  String get liveTranscript => _liveTranscript;
  bool get isSpeaking => _tts.isSpeaking;

  Future<void> initTts() async {
    await _tts.init();
  }

  Future<bool> _ensureStt() async {
    if (_sttAvailable) return true;

    final micStatus = await Permission.microphone.request();
    if (!micStatus.isGranted) {
      debugPrint('[Aura] Microphone permission denied');
      return false;
    }

    if (!_sttInitialized) {
      _sttAvailable = await _stt.initialize(
        onError: (error) {
          debugPrint('[Aura] STT error: ${error.errorMsg}');
          if (_aiState == AiState.listening) {
            _aiState = AiState.idle;
            _liveTranscript = '';
            _sendingFromVoice = false;
            notifyListeners();
          }
        },
        onStatus: (status) {
          debugPrint('[Aura] STT status: $status');
          if ((status == 'done' || status == 'notListening') &&
              _aiState == AiState.listening) {
            // Only send from here if onResult didn't already handle it
            if (!_sendingFromVoice && _liveTranscript.isNotEmpty) {
              _stopListeningAndSend();
            } else if (!_sendingFromVoice) {
              _aiState = AiState.idle;
              notifyListeners();
            }
          }
        },
      );
      _sttInitialized = true;
      debugPrint('[Aura] STT initialized: $_sttAvailable');
    }

    return _sttAvailable;
  }

  Future<void> initStt() async {
    await _ensureStt();
  }

  Future<void> toggleListening() async {
    if (_aiState == AiState.listening) {
      if (_liveTranscript.isNotEmpty) {
        await _stopListeningAndSend();
      } else {
        await _stopListening();
      }
      return;
    }

    if (_tts.isSpeaking) {
      await _tts.stop();
    }

    final ready = await _ensureStt();
    if (!ready) return;

    _aiState = AiState.listening;
    _liveTranscript = '';
    _sendingFromVoice = false;
    notifyListeners();

    try {
      await _stt.listen(
        onResult: (result) {
          _liveTranscript = result.recognizedWords;
          debugPrint('[Aura] Transcript: $_liveTranscript (final: ${result.finalResult})');
          notifyListeners();

          if (result.finalResult && _liveTranscript.isNotEmpty && !_sendingFromVoice) {
            _sendingFromVoice = true;
            _stopListeningAndSend();
          }
        },
        listenFor: const Duration(seconds: 30),
        pauseFor: const Duration(seconds: 3),
      );
    } catch (e) {
      debugPrint('[Aura] STT listen error: $e');
      _aiState = AiState.idle;
      _sendingFromVoice = false;
      notifyListeners();
    }
  }

  Future<void> _stopListening() async {
    await _stt.stop();
    _aiState = AiState.idle;
    _liveTranscript = '';
    _sendingFromVoice = false;
    notifyListeners();
  }

  Future<void> _stopListeningAndSend() async {
    _sendingFromVoice = true;
    final text = _liveTranscript;
    await _stt.stop();
    _liveTranscript = '';
    if (text.isNotEmpty) {
      await sendMessage(text);
    } else {
      _aiState = AiState.idle;
      notifyListeners();
    }
    _sendingFromVoice = false;
  }

  Future<void> stopTts() async {
    await _tts.stop();
    notifyListeners();
  }

  Future<void> sendMessage(String text) async {
    if (text.trim().isEmpty) return;

    _messages.add(ChatMessage.user(text.trim()));
    _aiState = AiState.thinking;
    notifyListeners();

    String? responseText;

    try {
      final response = await _agent.processUserMessage(text.trim());

      if (response.executionResult != null) {
        _aiState = AiState.executing;
        notifyListeners();

        final result = response.executionResult!;
        _messages.add(ChatMessage.assistant(
          response.displayText,
          executionStatus:
              result.success ? ExecutionStatus.success : ExecutionStatus.error,
          executionDetail: result.success ? result.message : result.errorDetail,
        ));
        responseText = response.displayText;
      } else {
        _messages.add(ChatMessage.assistant(response.displayText));
        responseText = response.displayText;
      }
    } catch (e) {
      _messages
          .add(ChatMessage.error('Something went wrong. Please try again.'));
    }

    _aiState = AiState.idle;
    notifyListeners();

    // Speak after UI updates
    if (responseText != null && !responseText.contains('{')) {
      await _tts.speak(responseText);
    }
  }

  @override
  void dispose() {
    _tts.dispose();
    super.dispose();
  }
}
