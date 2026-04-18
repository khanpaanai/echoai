import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/chat_notifier.dart';
import 'widgets/orb_visualizer.dart';
import 'widgets/chat_list.dart';
import 'widgets/input_bar.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    // Initialize speech-to-text and TTS
    final chat = context.read<ChatNotifier>();
    chat.initStt();
    chat.initTts();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Consumer<ChatNotifier>(
          builder: (context, chat, _) {
            return Column(
              children: [
                // App title
                Padding(
                  padding: const EdgeInsets.only(top: 8, bottom: 0),
                  child: Text(
                    'AURA',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 6,
                      color: Colors.white.withValues(alpha: 0.4),
                    ),
                  ),
                ),

                // Orb visualizer
                OrbVisualizer(state: chat.aiState),

                // Status indicator
                _StatusText(aiState: chat.aiState),

                // Chat messages
                Expanded(
                  child: ChatList(messages: chat.messages),
                ),

                // Input bar
                InputBar(
                  onSend: chat.sendMessage,
                  onMicTap: chat.toggleListening,
                  enabled: chat.aiState == AiState.idle,
                  aiState: chat.aiState,
                  liveTranscript: chat.liveTranscript,
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _StatusText extends StatelessWidget {
  final AiState aiState;

  const _StatusText({required this.aiState});

  @override
  Widget build(BuildContext context) {
    final (text, color) = switch (aiState) {
      AiState.thinking => ('Thinking...', Colors.white),
      AiState.listening => ('Listening...', const Color(0xFFFF6B6B)),
      AiState.executing => ('Executing...', const Color(0xFF4ECB71)),
      AiState.idle => (null, null),
    };

    if (text == null) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          color: color?.withValues(alpha: 0.5),
        ),
      ),
    );
  }
}
