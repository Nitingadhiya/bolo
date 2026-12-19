import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/audio/sound_service.dart';
import '../../core/l10n/content.dart';
import '../../core/l10n/language.dart';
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
import 'odd_one_out_logic.dart';

const oddOneOutId = 'odd_one_out';

/// "Which one is different?": tap the picture that does not belong.
class OddOneOutScreen extends StatefulWidget {
  const OddOneOutScreen({super.key, this.random});

  final Random? random;

  @override
  State<OddOneOutScreen> createState() => _OddOneOutScreenState();
}

class _OddOneOutScreenState extends State<OddOneOutScreen> {
  late final Random _random = widget.random ?? Random();
  late RoundController _round;
  late List<OddTask> _tasks;
  bool _found = false;
  int? _wrong;
  int _wrongTick = 0;
  final List<String> _words = [];

  @override
  void initState() {
    super.initState();
    _newRound();
  }

  void _newRound() {
    _round = RoundController()..onIdle = _prompt;
    _tasks = OddOneOutLogic.tasks(context.read<ProgressCubit>().state.levelOf(oddOneOutId), _random);
    _found = false;
    _words.clear();
  }

  OddTask get _task => _tasks[_round.task];

  void _prompt() => context.sayPhrase(whichIsDifferent);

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

  Future<void> _tap(int i) async {
    if (!_round.started || _round.done || _round.busy) return;
    final lang = context.language;
    final services = context.services;
    final item = _task.items[i];
    if (i == _task.odd) {
      _words.add('word.${item.sticker.id}');
      services.sound.play(Sfx.chime);
      context.say([item.sticker.name.of(lang), praises[_random.nextInt(praises.length)].of(lang)]);
      setState(() => _found = true);
      _round.correct();
      await Future<void>.delayed(const Duration(milliseconds: 1200));
      if (!mounted) return;
      final finished = _round.advance();
      setState(() => _found = false);
      if (finished) {
        services.sound.play(Sfx.fanfare);
        context.sayPhrase(roundDone);
      } else {
        await Future<void>.delayed(const Duration(milliseconds: 200));
        if (mounted) _prompt();
      }
    } else {
      services.sound.play(Sfx.boop);
      context.say([tryAgain.of(lang), whichIsDifferent.of(lang)]);
      setState(() {
        _wrong = i;
        _wrongTick++;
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
    final sub = lang == AppLanguage.english ? '' : '${whichIsDifferent.of(lang).latin} · Which one is different?';
    return RoundScaffold(
      controller: _round,
      background: const Color(0xFFFFF4DA),
      accent: const Color(0xFFE8A317),
      accentDark: const Color(0xFFB87D00),
      edge: const Color(0xFFF1E1B8),
      promptMain: Text(whichIsDifferent.of(lang).text),
      promptSub: sub,
      onRepeat: () {
        if (_round.started && !_round.done) _prompt();
      },
      onStart: _start,
      onRestart: _restart,
      onFinish: () => finishRound(context, gameId: oddOneOutId, round: _round, words: _words),
      child: ListenableBuilder(
        listenable: _round,
        builder: (context, _) {
          final items = _task.items;
          return Column(
            children: [
              Expanded(
                child: Center(
                  child: Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 16,
                    runSpacing: 16,
                    children: [
                      for (var i = 0; i < items.length; i++)
                        SizedBox(
                          width: 150,
                          height: 150,
                          child: Squishy(
                            key: ValueKey('odd-$i'),
                            label: items[i].sticker.name.en.text,
                            onTap: () => _tap(i),
                            child: Wobble(
                              tick: _wrong == i ? _wrongTick : 0,
                              child: AnimatedScale(
                                scale: _found && i == _task.odd ? 1.1 : 1,
                                duration: const Duration(milliseconds: 200),
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(28),
                                    border: _found && i == _task.odd ? Border.all(color: BoloColors.greenDark, width: 5) : null,
                                    boxShadow: [
                                      const BoxShadow(color: Color(0xFFF1E1B8), offset: Offset(0, 6)),
                                      if (_round.hint && i == _task.odd)
                                        const BoxShadow(color: Color(0xFFFFBE28), blurRadius: 24, spreadRadius: 3),
                                    ],
                                  ),
                                  child: Icon(items[i].sticker.icon, color: Color(items[i].argb), size: 96),
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              Align(
                alignment: Alignment.centerLeft,
                child: Mithu(mood: _round.mood, size: 70),
              ),
            ],
          );
        },
      ),
    );
  }
}
