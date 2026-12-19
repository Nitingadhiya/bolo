import 'package:flutter/material.dart';

import '../../core/l10n/content.dart';
import '../../core/painters/mithu_painter.dart';
import '../../core/services.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/hold_button.dart';
import '../../core/widgets/mithu.dart';
import '../parent/parent_gate_screen.dart' show HoldRing;

/// Shown when the parent's play limit is reached: Mithu is sleepy and
/// suggests a break. A grown-up can hold to keep playing.
class BreakScreen extends StatefulWidget {
  const BreakScreen({super.key});

  @override
  State<BreakScreen> createState() => _BreakScreenState();
}

class _BreakScreenState extends State<BreakScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.sayPhrase(mithuSleepy);
    });
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.language;
    return Scaffold(
      backgroundColor: const Color(0xFF2B3557),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Spacer(),
              const Mithu(mood: MithuMood.sleepy, size: 160),
              const SizedBox(height: 20),
              Text(
                mithuSleepy.of(lang).text,
                textAlign: TextAlign.center,
                style: bolo(28, weight: FontWeight.w900, color: Colors.white),
              ),
              const SizedBox(height: 8),
              Text(
                'Time for a break. See you soon!',
                textAlign: TextAlign.center,
                style: bolo(16, color: const Color(0xFFC8D2E6)),
              ),
              const Spacer(),
              Text('Grown-up: hold to keep playing', style: bolo(14, color: const Color(0xFFC8D2E6))),
              const SizedBox(height: 10),
              Transform.scale(
                scale: .55,
                child: HoldButton(
                  key: const ValueKey('break-hold'),
                  label: 'Grown-up: hold for 3 seconds to keep playing',
                  onComplete: () {
                    context.services.timer.reset();
                    Navigator.of(context).pop();
                  },
                  builder: (context, p) => HoldRing(progress: p, icon: Icons.play_arrow_rounded, track: const Color(0xFF3D4870)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
