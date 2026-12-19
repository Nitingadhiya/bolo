import 'dart:math';

import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/hold_button.dart';
import 'family_pass_screen.dart';
import 'parent_area_screen.dart';

enum GateTarget { parentArea, familyPass }

/// Press and hold for 3 seconds to reach grown-up screens (FR-14).
/// Purchases sit behind this gate too.
class ParentGateScreen extends StatefulWidget {
  const ParentGateScreen({super.key, required this.next, this.holdTime = const Duration(seconds: 3)});

  final GateTarget next;
  final Duration holdTime;

  @override
  State<ParentGateScreen> createState() => _ParentGateScreenState();
}

class _ParentGateScreenState extends State<ParentGateScreen> {
  double _progress = 0;

  void _open() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => widget.next == GateTarget.parentArea ? const ParentAreaScreen() : const FamilyPassScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: BoloColors.ink,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  style: TextButton.styleFrom(
                    backgroundColor: const Color(0xFF34415F),
                    foregroundColor: Colors.white,
                    minimumSize: const Size(0, 48),
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close_rounded),
                  label: Text('Cancel', style: bolo(16, color: Colors.white)),
                ),
              ),
              const Spacer(),
              Text(
                'For grown-ups',
                textAlign: TextAlign.center,
                style: bolo(30, weight: FontWeight.w900, color: Colors.white),
              ),
              const SizedBox(height: 8),
              Text(
                'Press and hold the lock for 3 seconds.',
                textAlign: TextAlign.center,
                style: bolo(17, weight: FontWeight.w700, color: const Color(0xFFC8D2E6)),
              ),
              const SizedBox(height: 32),
              Center(
                child: HoldButton(
                  key: const ValueKey('gate-lock'),
                  label: 'Press and hold for 3 seconds',
                  duration: widget.holdTime,
                  onComplete: _open,
                  builder: (context, progress) {
                    if (progress != _progress) {
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        if (mounted) setState(() => _progress = progress);
                      });
                    }
                    return HoldRing(progress: progress, icon: Icons.lock_rounded);
                  },
                ),
              ),
              const SizedBox(height: 24),
              Text(
                _progress == 0 ? 'Hold the lock' : 'Keep holding… ${(3 - _progress * 3).ceil()}',
                textAlign: TextAlign.center,
                style: bolo(16, color: BoloColors.yellow),
              ),
              const Spacer(),
              Text(
                'Letting go early resets the ring.',
                textAlign: TextAlign.center,
                style: bolo(14, weight: FontWeight.w700, color: const Color(0xFFAAB6CE)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A white disc with an icon, ringed by a yellow arc that fills as you hold.
class HoldRing extends StatelessWidget {
  const HoldRing({super.key, required this.progress, required this.icon, this.track = const Color(0xFF34415F)});

  final double progress;
  final IconData icon;
  final Color track;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _RingPainter(progress, track),
    child: SizedBox.square(
      dimension: 220,
      child: Center(
        child: Container(
          width: 150,
          height: 150,
          decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
          child: Icon(icon, size: 56, color: BoloColors.ink),
        ),
      ),
    ),
  );
}

class _RingPainter extends CustomPainter {
  const _RingPainter(this.value, this.track);

  final double value;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(10);
    canvas.drawArc(
      rect,
      0,
      2 * pi,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 14
        ..color = track,
    );
    if (value > 0) {
      canvas.drawArc(
        rect,
        -pi / 2,
        2 * pi * value,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 14
          ..strokeCap = StrokeCap.round
          ..color = BoloColors.yellow,
      );
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.value != value || old.track != track;
}
