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
import '../../features/progress/progress_cubit.dart';
import '../../features/settings/settings_cubit.dart';
import '../color_splash/color_splash_screen.dart' show Wobble;
import '../mini_game.dart';
import '../round_controller.dart';
import 'letter_match_logic.dart';

const letterMatchId = 'letter_match';

const _letterColours = [Color(0xFFE5484D), Color(0xFF2F6FE0), Color(0xFFC2369A), Color(0xFF2F8F46)];

/// Draw a line from each letter to the picture that starts with it.
/// Tapping a letter and then a picture works too.
class LetterMatchScreen extends StatefulWidget {
  const LetterMatchScreen({super.key, this.random});

  final Random? random;

  @override
  State<LetterMatchScreen> createState() => _LetterMatchScreenState();
}

class _LetterMatchScreenState extends State<LetterMatchScreen> {
  late final Random _random = widget.random ?? Random();
  late RoundController _round;
  late List<LetterBoard> _boards;
  late AppLanguage _lang;
  int _board = 0;
  final Set<int> _matched = {};
  int? _from; // letter being dragged or selected
  Offset? _pointer;
  int? _wrongPicture;
  int _wrongTick = 0;
  final List<String> _words = [];

  @override
  void initState() {
    super.initState();
    _newRound();
  }

  void _newRound() {
    _lang = context.read<SettingsCubit>().state.language;
    _boards = LetterMatchLogic.boards(context.read<ProgressCubit>().state.levelOf(letterMatchId), _lang, _random);
    _round = RoundController(tasks: _boards.fold(0, (s, b) => s + b.pairs.length))..onIdle = _prompt;
    _board = 0;
    _matched.clear();
    _from = null;
    _words.clear();
  }

  LetterBoard get _current => _boards[_board];

  void _prompt() => context.sayPhrase(matchLetters);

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

  Say _letterSay(LetterPair p) => Say(p.letter, firstLetterLatin(p.sticker.name.of(_lang)));

  void _pickLetter(int i) {
    if (!_round.started || _round.done || _round.busy || _matched.contains(i)) return;
    _round.armIdle();
    context.services.sound.play(Sfx.tap);
    context.say([_letterSay(_current.pairs[i])]);
    setState(() => _from = i);
  }

  Future<void> _dropOn(int pictureRow) async {
    final from = _from;
    if (from == null) return;
    final target = _current.pictureOrder[pictureRow];
    if (_matched.contains(target)) {
      setState(() => _from = _pointer = null);
      return;
    }
    final services = context.services;
    final pair = _current.pairs[from];
    if (target == from) {
      _words.add('word.${pair.sticker.id}');
      services.sound.play(Sfx.chime);
      context.say([_letterSay(pair), pair.sticker.name.of(_lang), praises[_random.nextInt(praises.length)].of(_lang)]);
      setState(() {
        _matched.add(from);
        _from = _pointer = null;
      });
      _round.correct();
      await Future<void>.delayed(const Duration(milliseconds: 1300));
      if (!mounted) return;
      final finished = _round.advance();
      if (finished) {
        services.sound.play(Sfx.fanfare);
        context.sayPhrase(roundDone);
      } else if (_matched.length == _current.pairs.length) {
        setState(() {
          _board++;
          _matched.clear();
        });
        _prompt();
      }
    } else {
      services.sound.play(Sfx.boop);
      context.say([tryAgain.of(_lang), _letterSay(pair)]);
      setState(() {
        _wrongPicture = pictureRow;
        _wrongTick++;
        _from = _pointer = null;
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
    final sub = lang == AppLanguage.english ? '' : '${matchLetters.of(lang).latin} · Match each letter to a picture';
    return RoundScaffold(
      controller: _round,
      background: const Color(0xFFE4F4FF),
      accent: const Color(0xFF2F6FE0),
      accentDark: const Color(0xFF1F4FAA),
      edge: const Color(0xFFC6DDF2),
      promptMain: Text(matchLetters.of(lang).text),
      promptSub: sub,
      onRepeat: () {
        if (_round.started && !_round.done) _prompt();
      },
      onStart: _start,
      onRestart: _restart,
      onFinish: () => finishRound(context, gameId: letterMatchId, round: _round, words: _words),
      child: ListenableBuilder(
        listenable: _round,
        builder: (context, _) => Column(
          children: [
            Expanded(
              child: Container(
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(32)),
                child: LayoutBuilder(builder: (context, box) => _boardView(box.biggest)),
              ),
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: Mithu(mood: _round.mood, size: 64),
            ),
          ],
        ),
      ),
    );
  }

  Widget _boardView(Size size) {
    final board = _current;
    final n = board.pairs.length;
    final rowH = size.height / n;
    final item = min(rowH * .72, 96.0);
    Offset letterAt(int i) => Offset(size.width * .2, (i + .5) * rowH);
    Offset pictureAt(int row) => Offset(size.width * .8, (row + .5) * rowH);
    int? near(Offset p, Offset Function(int) at) {
      for (var i = 0; i < n; i++) {
        if ((at(i) - p).distance < item * .5 + 24) return i;
      }
      return null;
    }

    final lines = <(Offset, Offset, Color)>[
      for (final i in _matched) (letterAt(i), pictureAt(board.pictureOrder.indexOf(i)), BoloColors.greenDark),
      if (_from != null && _pointer != null) (letterAt(_from!), _pointer!, BoloColors.ink),
    ];

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onPanStart: (d) {
        final i = near(d.localPosition, letterAt);
        if (i != null) {
          _pickLetter(i);
          setState(() => _pointer = d.localPosition);
        }
      },
      onPanUpdate: (d) {
        if (_from != null) setState(() => _pointer = d.localPosition);
      },
      onPanEnd: (_) {
        final p = _pointer;
        final row = p == null ? null : near(p, pictureAt);
        if (row != null) {
          _dropOn(row);
        } else {
          setState(() => _pointer = null);
        }
      },
      onTapUp: (d) {
        final letter = near(d.localPosition, letterAt);
        if (letter != null) return _pickLetter(letter);
        final row = near(d.localPosition, pictureAt);
        if (row != null && _from != null) _dropOn(row);
      },
      child: Stack(
        children: [
          Positioned.fill(child: CustomPaint(painter: _LinesPainter(lines))),
          for (var i = 0; i < n; i++)
            Positioned(
              left: letterAt(i).dx - item / 2,
              top: letterAt(i).dy - item / 2,
              width: item,
              height: item,
              child: Semantics(
                button: true,
                label: 'Letter ${board.pairs[i].letter}',
                child: Container(
                  key: ValueKey('letter-$i'),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: _from == i ? const Color(0xFFFFF3C4) : const Color(0xFFF5F8FD),
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: _round.hint && !_matched.contains(i) ? BoloColors.yellow : Colors.transparent, width: 4),
                  ),
                  child: FittedBox(
                    child: Padding(
                      padding: const EdgeInsets.all(6),
                      child: Text(
                        board.pairs[i].letter,
                        style: bolo(64, weight: FontWeight.w900, color: _letterColours[i % _letterColours.length], height: 1.1),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          for (var row = 0; row < n; row++)
            Positioned(
              left: pictureAt(row).dx - item / 2,
              top: pictureAt(row).dy - item / 2,
              width: item,
              height: item,
              child: Semantics(
                button: true,
                label: board.pairs[board.pictureOrder[row]].sticker.name.en.text,
                child: Wobble(
                  key: ValueKey('picture-$row'),
                  tick: _wrongPicture == row ? _wrongTick : 0,
                  child: Container(
                    decoration: BoxDecoration(color: const Color(0xFFF5F8FD), borderRadius: BorderRadius.circular(22)),
                    child: FittedBox(
                      child: Padding(
                        padding: const EdgeInsets.all(10),
                        child: Icon(
                          board.pairs[board.pictureOrder[row]].sticker.icon,
                          color: Color(board.pairs[board.pictureOrder[row]].sticker.argb),
                          size: 72,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _LinesPainter extends CustomPainter {
  const _LinesPainter(this.lines);

  final List<(Offset, Offset, Color)> lines;

  @override
  void paint(Canvas canvas, Size size) {
    for (final (a, b, c) in lines) {
      canvas.drawLine(
        a,
        b,
        Paint()
          ..color = c
          ..strokeWidth = 10
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(_LinesPainter old) => true;
}
