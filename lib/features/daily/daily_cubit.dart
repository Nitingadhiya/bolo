import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/l10n/content.dart';
import '../../core/storage/key_value_store.dart';

String dayKey(DateTime d) => '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

class DailyState extends Equatable {
  const DailyState({this.visits = const {}, this.giftDay, this.hat = -1});

  /// Days the child opened the app, as yyyy-mm-dd.
  final Set<String> visits;

  /// The day the daily gift was last opened.
  final String? giftDay;

  /// Index into `hats` that Mithu wears, or -1 for none.
  final int hat;

  bool giftWaiting(DateTime now) => giftDay != dayKey(now);

  /// The current week, Monday first: whether each day was visited.
  List<bool> week(DateTime now) {
    final monday = DateTime(now.year, now.month, now.day).subtract(Duration(days: now.weekday - 1));
    return [for (var i = 0; i < 7; i++) visits.contains(dayKey(monday.add(Duration(days: i))))];
  }

  int daysThisWeek(DateTime now) => week(now).where((v) => v).length;

  DailyState copyWith({Set<String>? visits, String? giftDay, int? hat}) =>
      DailyState(visits: visits ?? this.visits, giftDay: giftDay ?? this.giftDay, hat: hat ?? this.hat);

  @override
  List<Object?> get props => [visits, giftDay, hat];
}

/// Daily habits: visits for the week strip, the once-a-day gift and the hat
/// Mithu wears. Missing a day costs nothing: there is no streak to lose.
class DailyCubit extends Cubit<DailyState> {
  DailyCubit(this._store, {DateTime Function()? clock}) : _clock = clock ?? DateTime.now, super(_load(_store));

  static const _visitsKey = 'daily.visits';
  static const _giftKey = 'daily.gift';
  static const _hatKey = 'daily.hat';
  static const _keepDays = 60;

  final KeyValueStore _store;
  final DateTime Function() _clock;

  DateTime get now => _clock();

  static DailyState _load(KeyValueStore store) {
    final v = store.read(_visitsKey);
    return DailyState(
      visits: v is List ? v.cast<String>().toSet() : <String>{},
      giftDay: store.read(_giftKey) as String?,
      hat: (store.read(_hatKey) as int?) ?? -1,
    );
  }

  /// Records today's visit.
  Future<void> checkIn() async {
    final today = dayKey(now);
    if (state.visits.contains(today)) return;
    final sorted = [...state.visits, today]..sort();
    final kept = sorted.length > _keepDays ? sorted.sublist(sorted.length - _keepDays) : sorted;
    emit(state.copyWith(visits: kept.toSet()));
    await _store.write(_visitsKey, kept);
  }

  /// Marks today's gift as opened. Returns false if it was already opened.
  Future<bool> openGift() async {
    if (!state.giftWaiting(now)) return false;
    final today = dayKey(now);
    emit(state.copyWith(giftDay: today));
    await _store.write(_giftKey, today);
    return true;
  }

  Future<void> wearHat(int index) async {
    final hat = index.clamp(-1, hats.length - 1);
    emit(state.copyWith(hat: hat));
    await _store.write(_hatKey, hat);
  }
}
