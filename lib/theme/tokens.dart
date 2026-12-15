import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

/// Colour tokens taken from the PlantPal design canvas.
class PP {
  PP._();

  // Surfaces
  static const bone = Color(0xFFE9E7DC); // app background
  static const card = Color(0xFFF4F6F9); // cards, fields, icon buttons
  static const line = Color(0xFFECDB9C); // 1px inset card border
  static const mint = Color(0xFFC5E0B7); // plant stage
  static const sand = Color(0xFFEFDFA9); // warm accent / warnings
  static const stone = Color(0xFFD8D6C8); // dividers, disabled
  static const stone2 = Color(0xFFB5B3A4); // outline buttons
  static const stone3 = Color(0xFFCFCDBE); // secondary outline buttons
  static const paper = Color(0xFFF0EFE6);

  // Ink
  static const ink = Color(0xFF2A3244);
  static const ink2 = Color(0xFF3D465A);
  static const mute = Color(0xFF565E70);
  static const mute2 = Color(0xFF636B7B);
  static const white = Color(0xFFFFFFFF);

  // Brand
  static const teal = Color(0xFF0A7062);
  static const lime = Color(0xFFA9D397);

  // Dark greens (splash, onboarding, auth headers)
  static const forest = Color(0xFF08332D);
  static const deep = Color(0xFF085A4E);
  static const pine = Color(0xFF15493F);
  static const dot = Color(0xFF215A51);
  static const fog = Color(0xFFC2D4CE);
  static const glass = Color(0xC709423A); // rgba(9,66,58,.78)
  static const glassLine = Color(0x29FFFFFF);

  // Navigation
  static const navPill = Color(0xFF475167);
  static const navIcon = Color(0xFFDDE1EA);

  // States
  static const like = Color(0xFFD9574C);
  static const danger = Color(0xFFC2423A);
  static const danger2 = Color(0xFFB8372E);

  static const scrim = Color(0x802A3244); // rgba(42,50,68,.5)

  static const radius = 6.0;
  static const radiusLg = 10.0;
}

/// Type styles. Headings are DynaPuff bold, upper-cased by [PPHeading].
class PPType {
  PPType._();

  static const family = 'DynaPuff';

  static TextStyle body(
    double size, {
    Color color = PP.ink,
    FontWeight weight = FontWeight.w400,
    double height = 1.25,
  }) => TextStyle(
    fontFamily: family,
    fontSize: size,
    fontWeight: weight,
    height: height,
    color: color,
  );

  static TextStyle head(
    double size, {
    Color color = PP.ink,
    double height = 1.1,
  }) => TextStyle(
    fontFamily: family,
    fontSize: size,
    fontWeight: FontWeight.w700,
    height: height,
    letterSpacing: .2,
    color: color,
  );
}

ThemeData buildTheme() {
  final base = ThemeData(
    useMaterial3: true,
    fontFamily: PPType.family,
    scaffoldBackgroundColor: PP.bone,
    colorScheme: ColorScheme.fromSeed(
      seedColor: PP.teal,
      primary: PP.teal,
      surface: PP.bone,
      onSurface: PP.ink,
    ),
    splashFactory: InkRipple.splashFactory,
    textSelectionTheme: const TextSelectionThemeData(
      cursorColor: PP.teal,
      selectionColor: Color(0x550A7062),
      selectionHandleColor: PP.teal,
    ),
  );
  return base.copyWith(
    textTheme: base.textTheme.apply(bodyColor: PP.ink, displayColor: PP.ink),
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: CupertinoPageTransitionsBuilder(),
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
      },
    ),
  );
}
