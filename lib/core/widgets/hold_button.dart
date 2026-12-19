import 'package:flutter/material.dart';

/// Press and hold for [duration] to confirm; letting go early starts over.
/// Uses raw pointer events, because a gesture recognizer would cancel the
/// hold when it turns into a long press.
class HoldButton extends StatefulWidget {
  const HoldButton({
    super.key,
    required this.onComplete,
    required this.builder,
    required this.label,
    this.duration = const Duration(seconds: 3),
  });

  final VoidCallback onComplete;
  final Widget Function(BuildContext context, double progress) builder;
  final String label;
  final Duration duration;

  @override
  State<HoldButton> createState() => _HoldButtonState();
}

class _HoldButtonState extends State<HoldButton> with SingleTickerProviderStateMixin {
  late final AnimationController _hold = AnimationController(vsync: this, duration: widget.duration)
    ..addStatusListener((s) {
      if (s == AnimationStatus.completed) widget.onComplete();
    });

  void _release() {
    if (_hold.status != AnimationStatus.completed) {
      _hold.stop();
      _hold.value = 0;
    }
  }

  @override
  void dispose() {
    _hold.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: widget.label,
      child: Listener(
        behavior: HitTestBehavior.opaque,
        onPointerDown: (_) => _hold.forward(from: 0),
        onPointerUp: (_) => _release(),
        onPointerCancel: (_) => _release(),
        child: AnimatedBuilder(animation: _hold, builder: (context, _) => widget.builder(context, _hold.value)),
      ),
    );
  }
}
