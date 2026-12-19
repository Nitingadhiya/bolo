import 'package:flutter/widgets.dart';

/// Counts play time in this sitting, for the healthy play limit. Time spent
/// with the app in the background does not count, and a break of 30 minutes
/// or more starts a fresh sitting.
class PlayTimer with WidgetsBindingObserver {
  PlayTimer({DateTime Function()? clock}) : _clock = clock ?? DateTime.now {
    _resumedAt = _clock();
  }

  static const freshAfter = Duration(minutes: 30);

  final DateTime Function() _clock;
  Duration _banked = Duration.zero;
  DateTime? _resumedAt;
  DateTime? _pausedAt;

  Duration get played => _banked + (_resumedAt == null ? Duration.zero : _clock().difference(_resumedAt!));

  bool overLimit(int minutes) => minutes > 0 && played >= Duration(minutes: minutes);

  /// A grown-up chose to keep playing: start counting again.
  void reset() {
    _banked = Duration.zero;
    _resumedAt = _clock();
  }

  void pause() {
    if (_resumedAt == null) return;
    _banked += _clock().difference(_resumedAt!);
    _resumedAt = null;
    _pausedAt = _clock();
  }

  void resume() {
    if (_resumedAt != null) return;
    if (_pausedAt != null && _clock().difference(_pausedAt!) >= freshAfter) _banked = Duration.zero;
    _resumedAt = _clock();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      resume();
    } else if (state == AppLifecycleState.paused || state == AppLifecycleState.hidden) {
      pause();
    }
  }
}
