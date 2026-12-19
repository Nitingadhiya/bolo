import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app.dart';
import 'core/audio/sound_service.dart';
import 'core/audio/voice_service.dart';
import 'core/services.dart';
import 'core/storage/key_value_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  final store = await HiveStore.open();
  final voice = TtsVoiceService();
  // Do not hold the first frame for the speech engine (FR-1: home in under 2 s).
  voice.init();
  runApp(
    BoloApp(
      services: BoloServices(voice: voice, sound: AudioSoundService(), store: store),
    ),
  );
}
