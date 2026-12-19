import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/l10n/language.dart';
import '../../core/storage/key_value_store.dart';

class SettingsState extends Equatable {
  const SettingsState({this.language = AppLanguage.gujarati, this.soundOn = true});

  final AppLanguage language;

  /// Music and effects only; the voice always stays on (FR-15).
  final bool soundOn;

  SettingsState copyWith({AppLanguage? language, bool? soundOn}) =>
      SettingsState(language: language ?? this.language, soundOn: soundOn ?? this.soundOn);

  @override
  List<Object?> get props => [language, soundOn];
}

class SettingsCubit extends Cubit<SettingsState> {
  SettingsCubit(this._store)
    : super(
        SettingsState(language: AppLanguage.fromCode(_store.read(_langKey) as String?), soundOn: (_store.read(_soundKey) as bool?) ?? true),
      );

  static const _langKey = 'settings.language';
  static const _soundKey = 'settings.sound';

  final KeyValueStore _store;

  Future<void> setLanguage(AppLanguage language) async {
    emit(state.copyWith(language: language));
    await _store.write(_langKey, language.code);
  }

  Future<void> setSound(bool on) async {
    emit(state.copyWith(soundOn: on));
    await _store.write(_soundKey, on);
  }
}
