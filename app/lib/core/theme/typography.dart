import 'package:flutter/material.dart';

import 'tokens.dart';

/// Big Shoulders for big numbers and headlines (the tournament-board
/// voice); Archivo for everything people read.
TextTheme buildTextTheme(Color ink, Color muted) {
  TextStyle numbers(double size, FontWeight weight, {double height = 1.0}) =>
      TextStyle(
        fontFamily: PiscatioFonts.display,
        fontWeight: weight,
        fontSize: size,
        height: height,
        color: ink,
      );
  TextStyle headline(double size) => TextStyle(
    fontFamily: PiscatioFonts.display,
    fontWeight: FontWeight.w800,
    fontSize: size,
    height: 1.05,
    color: ink,
  );
  TextStyle text(
    double size,
    FontWeight weight, {
    double height = 1.35,
    Color? color,
    double letterSpacing = 0,
  }) => TextStyle(
    fontFamily: PiscatioFonts.text,
    fontWeight: weight,
    fontSize: size,
    height: height,
    letterSpacing: letterSpacing,
    color: color ?? ink,
  );

  return TextTheme(
    displayLarge: numbers(80, FontWeight.w900, height: 0.95),
    displayMedium: numbers(54, FontWeight.w800),
    displaySmall: numbers(38, FontWeight.w800),
    headlineLarge: headline(40),
    headlineMedium: headline(32),
    headlineSmall: headline(26),
    titleLarge: text(20, FontWeight.w700, height: 1.25),
    titleMedium: text(17, FontWeight.w600, height: 1.3),
    titleSmall: text(15, FontWeight.w600, height: 1.3),
    bodyLarge: text(17, FontWeight.w400, height: 1.45),
    bodyMedium: text(15, FontWeight.w400, height: 1.45),
    bodySmall: text(13, FontWeight.w400, height: 1.4, color: muted),
    labelLarge: text(16, FontWeight.w600, height: 1.2),
    labelMedium: text(14, FontWeight.w500, height: 1.2),
    labelSmall: text(12, FontWeight.w500, height: 1.2, color: muted),
  );
}

/// Tabular figures so a ticking timer does not jitter.
const tabularFigures = [FontFeature.tabularFigures()];
