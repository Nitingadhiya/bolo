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
import '../color_splash/color_splash_screen.dart' show Wobble;
import '../mini_game.dart';
import '../round_controller.dart';
import 'count_fruits_logic.dart';

const countFruitsId = 'count_fruits';

class CountFruitsScreen extends StatefulWidget {
  const CountFruitsScreen({super.key, this.random});

  final Random? random;

  @override
  State<CountFruitsScreen> createState() => _CountFruitsScreenState();
}

class _CountFruitsScreenState extends State<CountFruitsScreen> {
  late final Random _random = widget.random ?? Random();
  late RoundController _round;
  late List<CountTask> _tasks;
  final List<int> _counted = [];
  int _bounce = -1;
  int _bounceTick = 0;
  int? _wrong;
  int _wrongTick = 0;
  final List<String> _words = [];

  @override
  void initState() {
    super.initState();
    _newRound();
  }

  void _newRound() {
    _round = RoundController()..onIdle = _hintPrompt;
    _tasks = CountFruitsLogic.tasks(context.read<ProgressCubit>().state.levelOf(countFruitsId), _random);
    _counted.clear();
    _words.clear();
  }

  CountTask get _task => _tasks[_round.task];

  void _prompt() {
    final lang = context.language;
    context.say([howManyFruit[_task.fruit]!.of(lang), tapEachToCount.of(lang)]);
  }

  void _hintPrompt() {
    final lang = context.language;
    context.say(_counted.length >= _task.count ? [howManyFruit[_task.fruit]!.of(lang)] : [tapEachToCount.of(lang)]);
  }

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

  void _tapFruit(int index) {
    if (!_round.started || _round.done || _round.busy) return;
    _round.armIdle();
    var number = _counted.indexOf(index) + 1;
    if (number == 0) {
      _counted.add(index);
      number = _counted.length;
    }
    context.services.sound.count(number);
    context.sayPhrase(numberNames[number]);
    setState(() {
      _bounce = index;
      _bounceTick++;
    });
  }

  Future<void> _pick(int value) async {
    if (!_round.started || _round.done || _round.busy) return;
    final lang = context.language;
    final services = context.services;
    if (value == _task.count) {
      _words
        ..add('num.$value')
        ..add('fruit.${_task.fruit.name}');
      services.sound.play(Sfx.chime);
      context.say([numberNames[value].of(lang), praises[_random.nextInt(praises.length)].of(lang)]);
      _round.correct();
      await Future<void>.delayed(const Duration(milliseconds: 1400));
      if (!mounted) return;
      final finished = _round.advance();
      setState(() {
        _counted.clear();
        _bounce = -1;
      });
      if (finished) {
        services.sound.play(Sfx.fanfare);
        context.sayPhrase(roundDone);
      } else {
        await Future<void>.delayed(const Duration(milliseconds: 200));
        if (mounted) _prompt();
      }
    } else {
      services.sound.play(Sfx.boop);
      context.say([tryAgain.of(lang), tapEachToCount.of(lang)]);
      setState(() {
        _wrong = value;
        _wrongTick++;
        _counted.clear(); // count together again
      });
      _round.wrong();
    }
  }

  @override
  void dispose() {
    _round.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<SettingsCubit>().state.language;
    final ask = howManyFruit[_task.fruit]!;
    final sub = lang == AppLanguage.english ? '' : '${ask.of(lang).latin} · ${ask.en.text}';
    return RoundScaffold(
      controller: _round,
      background: BoloColors.countRoom,
      accent: BoloColors.greenDark,
      accentDark: const Color(0xFF2C7A3D),
      edge: const Color(0xFFC6E3BE),
      promptMain: Text(ask.of(lang).text),
      promptSub: sub,
      onRepeat: () {
        if (_round.started && !_round.done) _prompt();
      },
      onStart: _start,
      onRestart: _restart,
      onFinish: () => finishRound(context, gameId: countFruitsId, round: _round, words: _words),
      child: ListenableBuilder(
        listenable: _round,
        builder: (context, _) {
          final task = _task;
          final fruitSize = task.count > 5 ? 64.0 : 88.0;
          final allCounted = _counted.length >= task.count;
          return Column(
            children: [
              Expanded(
                child: Container(
                  decoration: BoxDecoration(color: const Color(0xFFDDF3D8), borderRadius: BorderRadius.circular(40)),
                  child: Stack(
                    children: [
                      Center(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 16, 16, 70),
                          child: Wrap(
                            alignment: WrapAlignment.center,
                            spacing: 14,
                            runSpacing: 14,
                            children: [
                              for (var i = 0; i < task.count; i++)
                                _Fruit(
                                  key: ValueKey('fruit${_round.task}-$i'),
                                  kind: task.fruit,
                                  size: fruitSize,
                                  number: _counted.indexOf(i) + 1,
                                  bounceTick: _bounce == i ? _bounceTick : 0,
                                  glow: _round.hint && !_counted.contains(i),
                                  label: '${fruitNames[task.fruit]!.en.text} ${i + 1}',
                                  onTap: () => _tapFruit(i),
                                ),
                            ],
                          ),
                        ),
                      ),
                      Positioned(left: 10, bottom: 10, child: Mithu(mood: _round.mood, size: 70)),
                      Positioned(
                        right: 18,
                        bottom: 18,
                        child: Text(
                          'Tap each one\nto count',
                          textAlign: TextAlign.right,
                          style: bolo(14, color: const Color(0xFF2F6B2A)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  for (final value in task.options)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 7),
                        child: Squishy(
                          key: ValueKey('option$value'),
                          label: '$value',
                          onTap: () => _pick(value),
                          child: Wobble(
                            tick: _wrong == value ? _wrongTick : 0,
                            child: Container(
                              height: 120,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(28),
                                boxShadow: [
                                  const BoxShadow(color: Color(0xFFC6E3BE), offset: Offset(0, 6)),
                                  if (_round.hint && allCounted && value == task.count)
                                    const BoxShadow(color: Color(0xFFFFBE28), blurRadius: 22, spreadRadius: 2),
                                ],
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text('$value', style: bolo(44, weight: FontWeight.w900, height: 1)),
                                  const SizedBox(height: 8),
                                  // Dots under each digit, for children who cannot read numbers yet.
                                  SizedBox(
                                    width: 74,
                                    child: Wrap(
                                      alignment: WrapAlignment.center,
                                      spacing: 4,
                                      runSpacing: 4,
                                      children: [
                                        for (var d = 0; d < value; d++)
                                          Container(
                                            width: 9,
                                            height: 9,
                                            decoration: const BoxDecoration(color: BoloColors.ink, shape: BoxShape.circle),
                                          ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Fruit extends StatelessWidget {
  const _Fruit({
    super.key,
    required this.kind,
    required this.size,
    required this.number,
    required this.bounceTick,
    required this.glow,
    required this.label,
    required this.onTap,
  });

  final FruitKind kind;
  final double size;
  final int number;
  final int bounceTick;
  final bool glow;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    Widget art = SizedBox(
      width: size,
      height: size * 100 / 92,
      child: CustomPaint(painter: FruitPainter(kind, glow: glow)),
    );
    if (bounceTick > 0 && !reduce) {
      art = TweenAnimationBuilder<double>(
        key: ValueKey(bounceTick),
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 500),
        builder: (context, t, c) => Transform.translate(offset: Offset(0, -18 * sin(t * pi)), child: c),
        child: art,
      );
    }
    return Squishy(
      label: number > 0 ? '$label, counted $number' : label,
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          art,
          if (number > 0)
            Positioned(
              right: -4,
              top: -6,
              child: Container(
                width: 34,
                height: 34,
                alignment: Alignment.center,
                decoration: const BoxDecoration(color: BoloColors.ink, shape: BoxShape.circle),
                child: Text(
                  '$number',
                  style: bolo(19, weight: FontWeight.w900, color: Colors.white),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
