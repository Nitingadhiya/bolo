import 'dart:async';

import 'package:flutter/foundation.dart';

import '../core/painters/mithu_painter.dart';

/// The round loop shared by every game (FR-4 to FR-7, FR-17):
/// 5 tasks, a mistake counter, Mithu's mood, and a hint after 8 seconds
/// without a tap.
class RoundController extends ChangeNotifier {
  RoundController({this.tasks = 5, this.idleDelay = const Duration(seconds: 8)});

  final int tasks;
  final Duration idleDelay;

  int task = 0;
  int mistakes = 0;
  bool started = false;
  bool done = false;
  bool hint = false;

  /// Blocks taps while a correct answer plays out.
  bool busy = false;
  MithuMood mood = MithuMood.idle;

  /// Called when the hint turns on, so the game can repeat its prompt.
  VoidCallback? onIdle;

  final Stopwatch _watch = Stopwatch();
  Timer? _idle;
  Timer? _mood;
  bool _disposed = false;

  int get seconds => _watch.elapsed.inSeconds;

  void start() {
    started = true;
    _watch.start();
    _notify();
    armIdle();
  }

  /// Restarts the 8-second wait; call on every child interaction.
  void armIdle() {
    _idle?.cancel();
    if (done) return;
    _idle = Timer(idleDelay, () {
      hint = true;
      _notify();
      onIdle?.call();
    });
  }

  void correct() {
    _idle?.cancel();
    hint = false;
    busy = true;
    _setMood(MithuMood.happy);
  }

  void wrong() {
    mistakes++;
    _setMood(MithuMood.oops, back: const Duration(milliseconds: 900));
    armIdle();
  }

  /// Moves to the next task. Returns true when the round is finished.
  bool advance() {
    busy = false;
    hint = false;
    if (task >= tasks - 1) {
      done = true;
      mood = MithuMood.happy;
      _watch.stop();
      _idle?.cancel();
      _notify();
      return true;
    }
    task++;
    mood = MithuMood.idle;
    _notify();
    armIdle();
    return false;
  }

  /// For games with sub-steps (a shape placed but the board not finished).
  void settle() {
    busy = false;
    _setMood(MithuMood.idle);
    armIdle();
  }

  void _setMood(MithuMood m, {Duration? back}) {
    mood = m;
    _mood?.cancel();
    if (back != null) {
      _mood = Timer(back, () {
        mood = MithuMood.idle;
        _notify();
      });
    }
    _notify();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _idle?.cancel();
    _mood?.cancel();
    super.dispose();
  }
}
