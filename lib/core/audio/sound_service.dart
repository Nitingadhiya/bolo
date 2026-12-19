import 'package:audioplayers/audioplayers.dart';

enum Sfx { chime, boop, fanfare, pop, tap }

/// Short sound effects. Muted by the parent sound switch (FR-15); the voice
/// is never muted by it.
abstract class SoundService {
  bool enabled = true;
  Future<void> play(Sfx sfx);

  /// A rising note for counting aloud, 1 to 10.
  Future<void> count(int n);
  Future<void> dispose();
}

class AudioSoundService extends SoundService {
  final List<AudioPlayer> _pool = List.generate(4, (_) => AudioPlayer());
  int _next = 0;

  Future<void> _play(String file) async {
    if (!enabled) return;
    final player = _pool[_next];
    _next = (_next + 1) % _pool.length;
    try {
      await player.stop();
      await player.play(AssetSource('sounds/$file.wav'), mode: PlayerMode.lowLatency);
    } catch (_) {
      // A missing sound must never break play.
    }
  }

  @override
  Future<void> play(Sfx sfx) => _play(sfx.name);

  @override
  Future<void> count(int n) => _play('count_${n.clamp(1, 10)}');

  @override
  Future<void> dispose() async {
    for (final p in _pool) {
      await p.dispose();
    }
  }
}

/// Records what would have played; used in tests.
class FakeSoundService extends SoundService {
  final List<String> played = [];

  @override
  Future<void> play(Sfx sfx) async {
    if (enabled) played.add(sfx.name);
  }

  @override
  Future<void> count(int n) async {
    if (enabled) played.add('count_$n');
  }

  @override
  Future<void> dispose() async {}
}
