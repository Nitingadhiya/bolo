import 'package:flutter/material.dart';

/// A tappable that squashes a little when pressed (FR-18), with a proper
/// button role for screen readers.
class Squishy extends StatefulWidget {
  const Squishy({super.key, required this.child, this.onTap, required this.label, this.onTapDown});

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onTapDown;
  final String label;

  @override
  State<Squishy> createState() => _SquishyState();
}

class _SquishyState extends State<Squishy> {
  bool _down = false;

  void _set(bool v) {
    if (_down != v) setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return Semantics(
      button: true,
      label: widget.label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) {
          _set(true);
          widget.onTapDown?.call();
        },
        onTapUp: (_) => _set(false),
        onTapCancel: () => _set(false),
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: _down ? .93 : 1,
          duration: reduce ? Duration.zero : const Duration(milliseconds: 110),
          curve: Curves.easeOut,
          child: ExcludeSemantics(child: widget.child),
        ),
      ),
    );
  }
}
