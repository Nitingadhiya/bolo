import 'dart:math';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/l10n/content.dart';
import '../../core/storage/key_value_store.dart';

/// One finished round, kept for the parent's weekly report.
class RoundRecord extends Equatable {
  const RoundRecord({required this.gameId, required this.at, required this.mistakes, required this.seconds, required this.words});

  final String gameId;
  final DateTime at;
  final int mistakes;
  final int seconds;

  /// Word keys the child practised, e.g. `color.red`, `num.3`.
  final List<String> words;

  Map<String, Object> toJson() => {'g': gameId, 'at': at.millisecondsSinceEpoch, 'm': mistakes, 's': seconds, 'w': words};

  static RoundRecord fromJson(Map<dynamic, dynamic> j) => RoundRecord(
    gameId: j['g'] as String,
    at: DateTime.fromMillisecondsSinceEpoch(j['at'] as int),
    mistakes: j['m'] as int,
    seconds: j['s'] as int,
    words: (j['w'] as List).cast<String>(),
  );

  @override
  List<Object?> get props => [gameId, at, mistakes, seconds, words];
}

/// What finishing a round changed.
class RoundResult extends Equatable {
  const RoundResult({required this.stickerIndex, required this.isRepeat, required this.oldLevel, required this.newLevel, this.newHat});

  final int stickerIndex;

  /// All 24 were already earned: the child gets a repeat sticker (FR-13).
  final bool isRepeat;
  final int oldLevel;
  final int newLevel;

  /// Index into `hats` when this round unlocked a hat for Mithu.
  final int? newHat;

  @override
  List<Object?> get props => [stickerIndex, isRepeat, oldLevel, newLevel, newHat];
}

class ProgressState extends Equatable {
  const ProgressState({this.levels = const {}, this.earned = const [], this.history = const [], this.totalRounds = 0});

  /// Level 1 to 3 per game id (FR-9).
  final Map<String, int> levels;

  /// Sticker indexes in the order they were earned; the last is the newest.
  final List<int> earned;
  final List<RoundRecord> history;

  /// Every round ever finished; grows Mithu's tree and unlocks hats.
  final int totalRounds;

  /// Hats unlocked so far: one per [roundsPerHat] rounds.
  int get hatsUnlocked => (totalRounds ~/ roundsPerHat).clamp(0, hats.length);

  /// Rounds still to play for the next hat, or 0 when all are unlocked.
  int get roundsToNextHat => hatsUnlocked >= hats.length ? 0 : roundsPerHat - totalRounds % roundsPerHat;

  int levelOf(String gameId) => levels[gameId] ?? 1;
  int? get newest => earned.isEmpty ? null : earned.last;
  Set<int> get earnedSet => earned.toSet();

  List<RoundRecord> lastWeek(DateTime now) => history.where((r) => now.difference(r.at).inDays < 7).toList();

  ProgressState copyWith({Map<String, int>? levels, List<int>? earned, List<RoundRecord>? history, int? totalRounds}) => ProgressState(
    levels: levels ?? this.levels,
    earned: earned ?? this.earned,
    history: history ?? this.history,
    totalRounds: totalRounds ?? this.totalRounds,
  );

  @override
  List<Object?> get props => [levels, earned, history, totalRounds];
}

class ProgressCubit extends Cubit<ProgressState> {
  ProgressCubit(this._store, {Random? random, DateTime Function()? clock})
    : _random = random ?? Random(),
      _clock = clock ?? DateTime.now,
      super(_load(_store));

  static const maxLevel = 3;
  static const _levelsKey = 'progress.levels';
  static const _earnedKey = 'progress.earned';
  static const _historyKey = 'progress.history';
  static const _roundsKey = 'progress.rounds';
  static const _historyCap = 300;

  final KeyValueStore _store;
  final Random _random;
  final DateTime Function() _clock;

  static ProgressState _load(KeyValueStore store) {
    final levels = <String, int>{};
    final rawLevels = store.read(_levelsKey);
    if (rawLevels is Map) {
      rawLevels.forEach((k, v) => levels[k as String] = (v as int).clamp(1, maxLevel));
    }
    final rawEarned = store.read(_earnedKey);
    final earned = rawEarned is List ? rawEarned.cast<int>().where((i) => i >= 0 && i < stickers.length).toList() : <int>[];
    final rawHistory = store.read(_historyKey);
    final history = rawHistory is List ? rawHistory.whereType<Map>().map(RoundRecord.fromJson).toList() : <RoundRecord>[];
    final rounds = store.read(_roundsKey);
    return ProgressState(levels: levels, earned: earned, history: history, totalRounds: rounds is int ? rounds : history.length);
  }

  /// FR-10: 0 or 1 mistakes moves up one level; 5 or more moves down one.
  static int nextLevel(int level, int mistakes) {
    if (mistakes <= 1) return min(maxLevel, level + 1);
    if (mistakes >= 5) return max(1, level - 1);
    return level;
  }

  /// Records a finished round, updates the level and awards a sticker
  /// picked at random from those not yet earned (FR-11, FR-13).
  Future<RoundResult> finishRound({
    required String gameId,
    required int mistakes,
    required int seconds,
    required List<String> words,
  }) async {
    final oldLevel = state.levelOf(gameId);
    final newLevel = nextLevel(oldLevel, mistakes);
    final (sticker, isRepeat, earned) = _pickSticker();
    final record = RoundRecord(gameId: gameId, at: _clock(), mistakes: mistakes, seconds: seconds, words: words);
    var history = [...state.history, record];
    if (history.length > _historyCap) history = history.sublist(history.length - _historyCap);
    final hatsBefore = state.hatsUnlocked;

    emit(state.copyWith(levels: {...state.levels, gameId: newLevel}, earned: earned, history: history, totalRounds: state.totalRounds + 1));
    await _save();
    return RoundResult(
      stickerIndex: sticker,
      isRepeat: isRepeat,
      oldLevel: oldLevel,
      newLevel: newLevel,
      newHat: state.hatsUnlocked > hatsBefore ? state.hatsUnlocked - 1 : null,
    );
  }

  /// The daily gift: one bonus sticker, chosen like a round's sticker.
  Future<int> awardBonusSticker() async {
    final (sticker, _, earned) = _pickSticker();
    emit(state.copyWith(earned: earned));
    await _save();
    return sticker;
  }

  (int, bool, List<int>) _pickSticker() {
    final remaining = [
      for (var i = 0; i < stickers.length; i++)
        if (!state.earnedSet.contains(i)) i,
    ];
    final isRepeat = remaining.isEmpty;
    final sticker = isRepeat ? _random.nextInt(stickers.length) : remaining[_random.nextInt(remaining.length)];
    final earned = isRepeat ? [...state.earned.where((i) => i != sticker), sticker] : [...state.earned, sticker];
    return (sticker, isRepeat, earned);
  }

  /// Reset from the parent area (FR-15).
  Future<void> reset() async {
    emit(const ProgressState());
    await _save();
  }

  Future<void> _save() async {
    await _store.write(_levelsKey, state.levels);
    await _store.write(_earnedKey, state.earned);
    await _store.write(_historyKey, state.history.map((r) => r.toJson()).toList());
    await _store.write(_roundsKey, state.totalRounds);
  }
}

/// Answers to the Family Pass question "Would you pay for this?", kept on the
/// device so the person running the fun test can read them in the parent area.
class SurveyStore {
  SurveyStore(this._store);

  static const _key = 'survey.familyPass';
  final KeyValueStore _store;

  Map<String, int> get counts {
    final raw = _store.read(_key);
    final out = {'Yes': 0, 'Maybe': 0, 'No': 0};
    if (raw is Map) raw.forEach((k, v) => out[k as String] = v as int);
    return out;
  }

  Future<void> add(String answer) => _store.write(_key, {...counts, answer: (counts[answer] ?? 0) + 1});
}
