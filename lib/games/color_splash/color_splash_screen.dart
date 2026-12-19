import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/audio/sound_service.dart';
import '../../core/l10n/content.dart';
import '../../core/l10n/language.dart';
import '../../core/painters/game_painters.dart';
import '../../core/services.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/mithu.dart';
import '../../core/widgets/round_scaffold.dart';
import '../../core/widgets/squishy.dart';
import '../../features/progress/progress_cubit.dart';
import '../../features/settings/settings_cubit.dart';
import '../mini_game.dart';
import '../round_controller.dart';
import 'color_splash_logic.dart';

const colorSplashId = 'color_splash';

class ColorSplashScreen extends StatefulWidget {
  const ColorSplashScreen({super.key, this.random});

  final Random? random;

  @override
  State<ColorSplashScreen> createState() => _ColorSplashScreenState();
}

class _ColorSplashScreenState extends State<ColorSplashScreen> with SingleTickerProviderStateMixin {
  late final Random _random = widget.random ?? Random();
  late final AnimationController _bob = AnimationController(vsync: this, duration: const Duration(seconds: 4))..repeat();
  late RoundController _round;
  late List<ColorTask> _tasks;
  String? _popped;
  String? _wrong;
  int _wrongTick = 0;
  final List<String> _words = [];

  @override
  void initState() {
    super.initState();
    _newRound();
  }

  void _newRound() {
    _round = RoundController()..onIdle = _prompt;
    _tasks = ColorSplashLogic.tasks(context.read<ProgressCubit>().state.levelOf(colorSplashId), _random);
    _popped = null;
    _wrong = null;
    _words.clear();
  }

  ColorTask get _task => _tasks[_round.task];

  List<Say> _promptParts() {
    final lang = context.language;
    final color = _task.target.name.of(lang);
    return lang == AppLanguage.english ? [tapThe, color, balloonTapWords.en] : [color, balloonTapWords.of(lang)];
  }

  void _prompt() => context.say(_promptParts());

  void _start() {
    _round.start();
    _prompt();
  }

  void _restart() {
    setState(() {
      _round.dispose();
      _newRound();
    });
    _start();
  }

  Future<void> _tap(GameColor balloon) async {
    if (!_round.started || _round.done || _round.busy) return;
    final lang = context.language;
    final services = context.services;
    if (balloon.id == _task.target.id) {
      _words.add('color.${balloon.id}');
      services.sound.play(Sfx.pop);
      services.sound.play(Sfx.chime);
      context.say([praises[_random.nextInt(praises.length)].of(lang)]);
      setState(() => _popped = balloon.id);
      _round.correct();
      await Future<void>.delayed(const Duration(milliseconds: 1100));
      if (!mounted) return;
      final finished = _round.advance();
      setState(() => _popped = null);
      if (finished) {
        services.sound.play(Sfx.fanfare);
        context.sayPhrase(roundDone);
      } else {
        await Future<void>.delayed(const Duration(milliseconds: 200));
        if (mounted) _prompt();
      }
    } else {
      services.sound.play(Sfx.boop);
      context.say([tryAgain.of(lang), ..._promptParts()]);
      setState(() {
        _wrong = balloon.id;
        _wrongTick++;
      });
      _round.wrong();
    }
  }

  @override
  void dispose() {
    _bob.dispose();
    _round.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<SettingsCubit>().state.language;
    final target = _task.target;
    final colorWord = target.name.of(lang).text;
    final main = lang == AppLanguage.english
        ? Text.rich(
            TextSpan(
              children: [
                const TextSpan(text: 'Tap the '),
                TextSpan(
                  text: colorWord,
                  style: TextStyle(color: Color(target.ink)),
                ),
                const TextSpan(text: ' balloon'),
              ],
            ),
          )
        : Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: colorWord,
                  style: TextStyle(color: Color(target.ink)),
                ),
                TextSpan(text: ' ${balloonTapWords.of(lang).text}'),
              ],
            ),
          );
    final sub = lang == AppLanguage.english
        ? ''
        : '${target.name.of(lang).latin} ${balloonTapWords.of(lang).latin} · Tap the ${target.name.en.text} balloon';

    return RoundScaffold(
      controller: _round,
      background: BoloColors.colorRoom,
      accent: BoloColors.red,
      accentDark: const Color(0xFFC83E45),
      edge: const Color(0xFFF0D6CE),
      promptMain: main,
      promptSub: sub,
      onRepeat: () {
        if (_round.started && !_round.done) _prompt();
      },
      onStart: _start,
      onRestart: _restart,
      onFinish: () => finishRound(context, gameId: colorSplashId, round: _round, words: _words),
      child: ListenableBuilder(
        listenable: _round,
        builder: (context, _) => LayoutBuilder(
          builder: (context, box) {
            final balloons = _task.balloons;
            final n = balloons.length;
            final bw = min(110.0, box.maxWidth / n - 8);
            final bh = min(bw * 300 / 110, box.maxHeight * .78);
            const stagger = [0.22, 0.04, 0.3, 0.12];
            return Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned(
                  left: -20,
                  right: -20,
                  bottom: -20,
                  height: 100,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFE1D6),
                      borderRadius: BorderRadius.vertical(top: Radius.elliptical(box.maxWidth, 80)),
                    ),
                  ),
                ),
                for (var i = 0; i < n; i++)
                  Positioned(
                    key: ValueKey('slot$i-${balloons[i].id}'),
                    left: (i + .5) * box.maxWidth / n - bw / 2,
                    top: stagger[i] * (box.maxHeight - bh),
                    width: bw,
                    height: bh,
                    child: _Balloon(
                      color: balloons[i],
                      bob: _bob,
                      phase: i * 1.7,
                      popped: _popped == balloons[i].id,
                      wobbleTick: _wrong == balloons[i].id ? _wrongTick : 0,
                      glow: _round.hint && balloons[i].id == target.id,
                      label: '${balloons[i].name.en.text} balloon',
                      onTap: () => _tap(balloons[i]),
                    ),
                  ),
                Positioned(left: 0, bottom: 0, child: Mithu(mood: _round.mood, size: 76)),
                Positioned(
                  right: 0,
                  bottom: 12,
                  child: Text(
                    'Level ${context.read<ProgressCubit>().state.levelOf(colorSplashId)}',
                    style: bolo(13, color: const Color(0xFF6B4A40)),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Balloon extends StatelessWidget {
  const _Balloon({
    required this.color,
    required this.bob,
    required this.phase,
    required this.popped,
    required this.wobbleTick,
    required this.glow,
    required this.label,
    required this.onTap,
  });

  final GameColor color;
  final Animation<double> bob;
  final double phase;
  final bool popped;
  final int wobbleTick;
  final bool glow;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    Widget art = CustomPaint(painter: BalloonPainter(Color(color.argb), Color(color.dark)), child: const SizedBox.expand());
    if (glow) {
      art = Stack(
        children: [
          Positioned.fill(
            child: Align(
              alignment: const Alignment(0, -.53),
              child: FractionallySizedBox(
                widthFactor: .9,
                heightFactor: .42,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [BoxShadow(color: const Color(0xFFFFBE28).withValues(alpha: .9), blurRadius: 28, spreadRadius: 6)],
                  ),
                ),
              ),
            ),
          ),
          art,
        ],
      );
    }
    art = Wobble(tick: wobbleTick, child: art);
    art = AnimatedOpacity(
      opacity: popped ? 0 : 1,
      duration: reduce ? Duration.zero : const Duration(milliseconds: 300),
      child: AnimatedScale(scale: popped ? 1.5 : 1, duration: reduce ? Duration.zero : const Duration(milliseconds: 300), child: art),
    );
    if (!reduce) {
      art = AnimatedBuilder(
        animation: bob,
        builder: (context, child) => Transform.translate(offset: Offset(0, 10 * sin(bob.value * 2 * pi + phase)), child: child),
        child: art,
      );
    }
    return Squishy(label: label, onTap: onTap, child: art);
  }
}

/// Shakes its child each time [tick] changes (a wrong answer, FR-7).
class Wobble extends StatelessWidget {
  const Wobble({super.key, required this.tick, required this.child});

  final int tick;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (tick == 0 || (MediaQuery.maybeDisableAnimationsOf(context) ?? false)) return child;
    return TweenAnimationBuilder<double>(
      key: ValueKey(tick),
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 450),
      builder: (context, t, c) => Transform.translate(
        offset: Offset(sin(t * pi * 4) * 10 * (1 - t), 0),
        child: Transform.rotate(angle: sin(t * pi * 4) * .07 * (1 - t), child: c),
      ),
      child: child,
    );
  }
}
