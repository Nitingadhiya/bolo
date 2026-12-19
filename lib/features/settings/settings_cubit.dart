import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/l10n/language.dart';
import '../../core/storage/key_value_store.dart';

class SettingsState extends Equatable {
  const SettingsState({this.language = AppLanguage.gujarati, this.soundOn = true, this.playLimitMinutes = 20});

  final AppLanguage language;

  /// Music and effects only; the voice always stays on (FR-15).
  final bool soundOn;

  /// Minutes of play before Mithu suggests a break; 0 means no limit.
  final int playLimitMinutes;

  static const limitChoices = [0, 10, 15, 20, 30];

  SettingsState copyWith({AppLanguage? language, bool? soundOn, int? playLimitMinutes}) => SettingsState(
    language: language ?? this.language,
    soundOn: soundOn ?? this.soundOn,
    playLimitMinutes: playLimitMinutes ?? this.playLimitMinutes,
  );

  @override
  List<Object?> get props => [language, soundOn, playLimitMinutes];
}

class SettingsCubit extends Cubit<SettingsState> {
  SettingsCubit(this._store)
    : super(
        SettingsState(
          language: AppLanguage.fromCode(_store.read(_langKey) as String?),
          soundOn: (_store.read(_soundKey) as bool?) ?? true,
          playLimitMinutes: (_store.read(_limitKey) as int?) ?? 20,
        ),
      );

  static const _langKey = 'settings.language';
  static const _soundKey = 'settings.sound';
  static const _limitKey = 'settings.playLimit';

  final KeyValueStore _store;

  Future<void> setLanguage(AppLanguage language) async {
    emit(state.copyWith(language: language));
    await _store.write(_langKey, language.code);
  }

  Future<void> setSound(bool on) async {
    emit(state.copyWith(soundOn: on));
    await _store.write(_soundKey, on);
  }

  Future<void> setPlayLimit(int minutes) async {
    emit(state.copyWith(playLimitMinutes: minutes));
    await _store.write(_limitKey, minutes);
  }
}
