import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../features/progress/progress_cubit.dart';
import '../features/settings/settings_cubit.dart';
import 'audio/sound_service.dart';
import 'audio/voice_service.dart';
import 'l10n/language.dart';
import 'storage/key_value_store.dart';

/// Everything screens need that is not state: voice, sound, storage.
class BoloServices {
  BoloServices({required this.voice, required this.sound, required this.store}) : survey = SurveyStore(store);

  final VoiceService voice;
  final SoundService sound;
  final KeyValueStore store;
  final SurveyStore survey;
}

extension BoloContext on BuildContext {
  BoloServices get services => read<BoloServices>();
  AppLanguage get language => read<SettingsCubit>().state.language;

  /// Says the parts in the child's language.
  void say(List<Say> parts) => services.voice.speak(parts, language);

  void sayPhrase(Phrase phrase) => say([phrase.of(language)]);
}
