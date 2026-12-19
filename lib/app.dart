import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/services.dart';
import 'core/theme/app_theme.dart';
import 'features/home/home_screen.dart';
import 'features/progress/progress_cubit.dart';
import 'features/settings/settings_cubit.dart';

class BoloApp extends StatelessWidget {
  const BoloApp({super.key, required this.services, this.progress, this.home});

  final BoloServices services;

  /// Injected in tests to control randomness and time.
  final ProgressCubit? progress;

  /// Lets tests open a screen directly.
  final Widget? home;

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider.value(
      value: services,
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => SettingsCubit(services.store)),
          BlocProvider(create: (_) => progress ?? ProgressCubit(services.store)),
        ],
        child: BlocListener<SettingsCubit, SettingsState>(
          listenWhen: (a, b) => a.soundOn != b.soundOn,
          listener: (_, state) => services.sound.enabled = state.soundOn,
          child: Builder(
            builder: (context) {
              services.sound.enabled = context.read<SettingsCubit>().state.soundOn;
              return MaterialApp(title: 'Bolo', debugShowCheckedModeBanner: false, theme: buildTheme(), home: home ?? const HomeScreen());
            },
          ),
        ),
      ),
    );
  }
}
