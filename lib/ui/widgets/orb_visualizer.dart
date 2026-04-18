import 'package:flutter/material.dart';
import '../../app_theme.dart';
import '../../state/chat_notifier.dart';
import '../painters/orb_painter.dart';

class OrbVisualizer extends StatefulWidget {
  final AiState state;

  const OrbVisualizer({super.key, required this.state});

  @override
  State<OrbVisualizer> createState() => _OrbVisualizerState();
}

class _OrbVisualizerState extends State<OrbVisualizer>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    )..repeat();
  }

  @override
  void didUpdateWidget(OrbVisualizer old) {
    super.didUpdateWidget(old);
    if (old.state != widget.state) {
      _updateAnimation();
    }
  }

  void _updateAnimation() {
    switch (widget.state) {
      case AiState.idle:
        _controller.duration = const Duration(seconds: 3);
      case AiState.thinking:
        _controller.duration = const Duration(milliseconds: 800);
      case AiState.executing:
        _controller.duration = const Duration(milliseconds: 400);
      case AiState.listening:
        _controller.duration = const Duration(milliseconds: 600);
    }
    // Restart with new duration
    if (_controller.isAnimating) {
      _controller.repeat();
    }
  }

  double get _intensity => switch (widget.state) {
        AiState.idle => 0.5,
        AiState.thinking => 1.0,
        AiState.executing => 1.5,
        AiState.listening => 1.2,
      };

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 200,
      width: double.infinity,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return CustomPaint(
            painter: OrbPainter(
              animationValue: _controller.value,
              primaryColor: AppTheme.primary,
              accentColor: AppTheme.accent,
              intensity: _intensity,
            ),
            size: Size.infinite,
          );
        },
      ),
    );
  }
}
