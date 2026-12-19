import 'package:flutter/material.dart';

/// Calm playroom colours (see the design concept board).
abstract final class BoloColors {
  static const ink = Color(0xFF1F2A44);
  static const inkSoft = Color(0xFF4A5670);
  static const inkLine = Color(0xFFDCE3EE);

  static const home = Color(0xFFF3F7FC);
  static const colorRoom = Color(0xFFFFF1EC);
  static const shapeRoom = Color(0xFFEEF4FF);
  static const countRoom = Color(0xFFF0F9EC);
  static const rewardRoom = Color(0xFFFFF6E5);
  static const stickerRoom = Color(0xFFF5F1FC);
  static const parentRoom = Color(0xFFF3F5F9);

  static const red = Color(0xFFF2545B);
  static const blue = Color(0xFF4C8DF6);
  static const yellow = Color(0xFFFFC94A);
  static const green = Color(0xFF5CC08A);
  static const greenDark = Color(0xFF3E9B52);
  static const orange = Color(0xFFFF9F43);
  static const purple = Color(0xFFB57BF2);
}

/// Text style with the right weight on the bundled variable fonts.
TextStyle bolo(double size, {FontWeight weight = FontWeight.w800, Color color = BoloColors.ink, double? height}) {
  return TextStyle(
    fontFamily: 'Nunito',
    fontFamilyFallback: const ['BalooBhai2', 'Baloo2'],
    fontSize: size,
    fontWeight: weight,
    fontVariations: [FontVariation.weight(weight.value.toDouble())],
    color: color,
    height: height,
  );
}

ThemeData buildTheme() {
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(seedColor: BoloColors.blue, surface: BoloColors.home),
    fontFamily: 'Nunito',
    fontFamilyFallback: const ['BalooBhai2', 'Baloo2'],
    scaffoldBackgroundColor: BoloColors.home,
  );
  return base.copyWith(
    textTheme: base.textTheme.apply(bodyColor: BoloColors.ink, displayColor: BoloColors.ink),
    pageTransitionsTheme: const PageTransitionsTheme(builders: {TargetPlatform.android: FadeForwardsPageTransitionsBuilder()}),
  );
}
