import 'package:flutter/material.dart';

import '../../games/round_controller.dart';
import '../l10n/content.dart';
import '../painters/mithu_painter.dart';
import '../services.dart';
import '../theme/app_theme.dart';
import 'mithu.dart';
import 'squishy.dart';

/// The frame every game shares: home button, 5 progress dots, a button that
/// repeats the prompt, the spoken prompt itself, the play area, Mithu, and
/// the start and finish screens (FR-4, FR-5, FR-8, FR-19).
class RoundScaffold extends StatelessWidget {
  const RoundScaffold({
    super.key,
    required this.controller,
    required this.background,
    required this.accent,
    required this.accentDark,
    required this.edge,
    required this.promptMain,
    required this.promptSub,
    required this.onRepeat,
    required this.onStart,
    required this.onRestart,
    required this.onFinish,
    required this.child,
    this.progress,
  });

  final RoundController controller;
  final Color background;
  final Color accent;
  final Color accentDark;
  final Color edge;
  final Widget promptMain;
  final String promptSub;
  final VoidCallback onRepeat;
  final VoidCallback onStart;
  final VoidCallback onRestart;
  final VoidCallback onFinish;
  final Widget child;

  /// Overrides the dot count (Shape Sorter counts shapes placed).
  final int? progress;

  @override
  Widget build(BuildContext context) {
    final lang = context.language;
    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        child: ListenableBuilder(
          listenable: controller,
          builder: (context, _) {
            final done = progress ?? controller.task;
            return Stack(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Squishy(
                            label: 'Back to home',
                            onTap: () => Navigator.of(context).pop(),
                            child: _roundIcon(Icons.home_rounded, Colors.white, BoloColors.ink, edge),
                          ),
                          Expanded(
                            child: Semantics(
                              label: 'Task ${done + 1} of ${controller.tasks}',
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  for (var i = 0; i < controller.tasks; i++)
                                    Container(
                                      width: 16,
                                      height: 16,
                                      margin: const EdgeInsets.symmetric(horizontal: 5),
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: i < done || controller.done
                                            ? accent
                                            : (i == done ? Colors.white : accent.withValues(alpha: .22)),
                                        border: i == done && !controller.done ? Border.all(color: accent, width: 3) : null,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                          Squishy(
                            label: 'Say it again',
                            onTap: onRepeat,
                            child: _roundIcon(Icons.volume_up_rounded, BoloColors.ink, Colors.white, null),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Center(
                        child: Squishy(
                          label: 'Say it again',
                          onTap: onRepeat,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(24),
                              boxShadow: [BoxShadow(color: edge, offset: const Offset(0, 4))],
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.volume_up_rounded, color: BoloColors.inkSoft, size: 22),
                                const SizedBox(width: 10),
                                Flexible(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      DefaultTextStyle(
                                        style: bolo(24, weight: FontWeight.w900),
                                        child: promptMain,
                                      ),
                                      if (promptSub.isNotEmpty)
                                        Text(
                                          promptSub,
                                          style: bolo(13, weight: FontWeight.w700, color: BoloColors.inkSoft),
                                        ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Expanded(child: child),
                    ],
                  ),
                ),
                if (!controller.started)
                  _Overlay(
                    background: background,
                    children: [
                      const Mithu(mood: MithuMood.idle, size: 120),
                      const SizedBox(height: 18),
                      Squishy(
                        label: 'Start the game',
                        onTap: onStart,
                        child: Container(
                          width: 160,
                          height: 160,
                          decoration: BoxDecoration(
                            color: accent,
                            shape: BoxShape.circle,
                            boxShadow: [BoxShadow(color: accentDark, offset: const Offset(0, 10))],
                          ),
                          child: const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 96),
                        ),
                      ),
                      const SizedBox(height: 22),
                      Text(tapToPlay.of(lang).text, style: bolo(24, weight: FontWeight.w900)),
                    ],
                  ),
                if (controller.done)
                  _Overlay(
                    background: background,
                    children: [
                      const Mithu(mood: MithuMood.happy, size: 130),
                      const SizedBox(height: 16),
                      Text(praises.first.of(lang).text, style: bolo(40, weight: FontWeight.w900)),
                      const SizedBox(height: 20),
                      Squishy(
                        label: 'Get my sticker',
                        onTap: onFinish,
                        child: Container(
                          width: 290,
                          height: 88,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: BoloColors.ink,
                            borderRadius: BorderRadius.circular(28),
                            boxShadow: const [BoxShadow(color: Color(0xFF0E1526), offset: Offset(0, 6))],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.star_rounded, color: BoloColors.yellow, size: 34),
                              const SizedBox(width: 10),
                              Text(
                                getSticker.of(lang).text,
                                style: bolo(24, weight: FontWeight.w900, color: Colors.white),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextButton(
                        onPressed: onRestart,
                        child: Text(
                          playAgain.of(lang).text,
                          style: bolo(18, color: BoloColors.inkSoft).copyWith(decoration: TextDecoration.underline),
                        ),
                      ),
                    ],
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _roundIcon(IconData icon, Color bg, Color fg, Color? shadow) => Container(
    width: 52,
    height: 52,
    decoration: BoxDecoration(
      color: bg,
      borderRadius: BorderRadius.circular(16),
      boxShadow: shadow == null ? null : [BoxShadow(color: shadow, offset: const Offset(0, 3))],
    ),
    child: Icon(icon, color: fg, size: 26),
  );
}

class _Overlay extends StatelessWidget {
  const _Overlay({required this.background, required this.children});

  final Color background;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Positioned.fill(
    child: ColoredBox(
      color: background.withValues(alpha: .95),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: children),
    ),
  );
}
