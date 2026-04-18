import 'package:flutter/material.dart';
import '../../app_theme.dart';
import '../../state/chat_notifier.dart';

class InputBar extends StatefulWidget {
  final ValueChanged<String> onSend;
  final VoidCallback onMicTap;
  final bool enabled;
  final AiState aiState;
  final String liveTranscript;

  const InputBar({
    super.key,
    required this.onSend,
    required this.onMicTap,
    this.enabled = true,
    this.aiState = AiState.idle,
    this.liveTranscript = '',
  });

  @override
  State<InputBar> createState() => _InputBarState();
}

class _InputBarState extends State<InputBar> {
  final _controller = TextEditingController();
  bool _hasText = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(() {
      final hasText = _controller.text.trim().isNotEmpty;
      if (hasText != _hasText) {
        setState(() => _hasText = hasText);
      }
    });
  }

  void _send() {
    final text = _controller.text.trim();
    if (text.isEmpty || !widget.enabled) return;
    widget.onSend(text);
    _controller.clear();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool get _isListening => widget.aiState == AiState.listening;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        left: 16,
        right: 8,
        top: 8,
        bottom: MediaQuery.of(context).padding.bottom + 8,
      ),
      decoration: BoxDecoration(
        color: AppTheme.bgDark,
        border: Border(
          top: BorderSide(
            color: Colors.white.withValues(alpha: 0.06),
          ),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Live transcript display when listening
          if (_isListening && widget.liveTranscript.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: AppTheme.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppTheme.primary.withValues(alpha: 0.3),
                  ),
                ),
                child: Text(
                  widget.liveTranscript,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.8),
                    fontSize: 14,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
            ),
          Row(
            children: [
              // Mic button
              _MicButton(
                isListening: _isListening,
                onTap: widget.onMicTap,
                enabled: widget.enabled || _isListening,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: _controller,
                  enabled: widget.enabled && !_isListening,
                  textInputAction: TextInputAction.send,
                  onSubmitted: (_) => _send(),
                  style: const TextStyle(color: Colors.white, fontSize: 15),
                  decoration: InputDecoration(
                    hintText:
                        _isListening ? 'Listening...' : 'Ask Aura anything...',
                  ),
                ),
              ),
              const SizedBox(width: 4),
              AnimatedOpacity(
                opacity: _hasText ? 1.0 : 0.3,
                duration: const Duration(milliseconds: 200),
                child: IconButton(
                  onPressed: _hasText && widget.enabled ? _send : null,
                  icon: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: _hasText && widget.enabled
                          ? const LinearGradient(
                              colors: [AppTheme.primary, AppTheme.accent],
                            )
                          : null,
                      color:
                          !_hasText || !widget.enabled ? AppTheme.surface : null,
                    ),
                    child: const Icon(
                      Icons.arrow_upward,
                      size: 18,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MicButton extends StatelessWidget {
  final bool isListening;
  final VoidCallback onTap;
  final bool enabled;

  const _MicButton({
    required this.isListening,
    required this.onTap,
    required this.enabled,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: isListening
              ? const LinearGradient(
                  colors: [Color(0xFFFF6B6B), Color(0xFFFF4757)],
                )
              : null,
          color: isListening ? null : AppTheme.surface,
          boxShadow: isListening
              ? [
                  BoxShadow(
                    color: const Color(0xFFFF6B6B).withValues(alpha: 0.4),
                    blurRadius: 12,
                    spreadRadius: 2,
                  ),
                ]
              : null,
        ),
        child: Icon(
          isListening ? Icons.stop : Icons.mic,
          size: 20,
          color: isListening
              ? Colors.white
              : Colors.white.withValues(alpha: 0.6),
        ),
      ),
    );
  }
}
