import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/services.dart';
import 'core/theme/app_theme.dart';
import 'features/daily/daily_cubit.dart';
import 'features/home/home_screen.dart';
import 'features/progress/progress_cubit.dart';
import 'features/settings/settings_cubit.dart';

class BoloApp extends StatefulWidget {
  const BoloApp({super.key, required this.services, this.progress, this.daily, this.home});

  final BoloServices services;

  /// Injected in tests to control randomness and time.
  final ProgressCubit? progress;
  final DailyCubit? daily;

  /// Lets tests open a screen directly.
  final Widget? home;

  @override
  State<BoloApp> createState() => _BoloAppState();
}

class _BoloAppState extends State<BoloApp> {
  BoloServices get services => widget.services;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(services.timer);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(services.timer);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider.value(
      value: services,
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => SettingsCubit(services.store)),
          BlocProvider(create: (_) => widget.progress ?? ProgressCubit(services.store)),
          BlocProvider(create: (_) => (widget.daily ?? DailyCubit(services.store))..checkIn()),
        ],
        child: BlocListener<SettingsCubit, SettingsState>(
          listenWhen: (a, b) => a.soundOn != b.soundOn,
          listener: (_, state) => services.sound.enabled = state.soundOn,
          child: Builder(
            builder: (context) {
              services.sound.enabled = context.read<SettingsCubit>().state.soundOn;
              return MaterialApp(
                title: 'Bolo',
                debugShowCheckedModeBanner: false,
                theme: buildTheme(),
                home: widget.home ?? const HomeScreen(),
              );
            },
          ),
        ),
      ),
    );
  }
}
