import 'package:flutter/material.dart';
import 'package:folomoney/config/colors.dart';
import 'package:google_fonts/google_fonts.dart';

import 'color_schemes.g.dart';
import 'constants.dart';

final ThemeData kLightTheme = _buildLightTheme();
final ThemeData kDarkTheme = _buildDarkTheme();

ThemeData _buildLightTheme() {
  final base = ThemeData.light().copyWith(colorScheme: lightColorScheme, textTheme: GoogleFonts.openSansTextTheme());
  return base.copyWith(
      textTheme: base.textTheme.copyWith(
          displayLarge: GoogleFonts.openSans(fontSize: 57, height: 64 / 57, letterSpacing: -0.25, fontWeight: FontWeight.w400, color: Colors.black),
          displayMedium: GoogleFonts.openSans(fontSize: 45, height: 52 / 45, letterSpacing: 0.0, fontWeight: FontWeight.w400, color: Colors.black),
          displaySmall: GoogleFonts.openSans(fontSize: 36, height: 44 / 36, letterSpacing: 0.0, fontWeight: FontWeight.w400, color: Colors.black),
          headlineLarge: GoogleFonts.openSans(fontSize: 32, height: 40 / 32, letterSpacing: 0.0, fontWeight: FontWeight.w400, color: Colors.black),
          headlineMedium: GoogleFonts.openSans(fontSize: 28, height: 36 / 28, letterSpacing: 0.0, fontWeight: FontWeight.w400, color: Colors.black),
          headlineSmall: GoogleFonts.openSans(fontSize: 24, height: 32 / 24, letterSpacing: 0.0, fontWeight: FontWeight.w400, color: Colors.black),
          titleLarge: GoogleFonts.openSans(fontSize: 22, height: 28 / 22, letterSpacing: 0.0, fontWeight: FontWeight.w400, color: Colors.black),
          titleMedium: GoogleFonts.openSans(fontSize: 16, height: 24 / 16, letterSpacing: 0.15, fontWeight: FontWeight.w500, color: Colors.black),
          titleSmall: GoogleFonts.openSans(fontSize: 14, height: 20 / 14, letterSpacing: 0.1, fontWeight: FontWeight.w500, color: Colors.black),
          labelLarge: GoogleFonts.openSans(fontSize: 14, height: 20 / 14, letterSpacing: 0.1, fontWeight: FontWeight.w500, color: Colors.black),
          labelMedium: GoogleFonts.openSans(fontSize: 12, height: 16 / 12, letterSpacing: 0.5, fontWeight: FontWeight.w500, color: Colors.black),
          labelSmall: GoogleFonts.openSans(fontSize: 11, height: 16 / 11, letterSpacing: 0.5, fontWeight: FontWeight.w500, color: Colors.black),
          bodyLarge: GoogleFonts.openSans(fontSize: 16, height: 24 / 16, letterSpacing: 0.5, fontWeight: FontWeight.w400, color: Colors.black),
          bodyMedium: GoogleFonts.openSans(fontSize: 14, height: 20 / 14, letterSpacing: 0.25, fontWeight: FontWeight.w400, color: Colors.black),
          bodySmall: GoogleFonts.openSans(fontSize: 12, height: 16 / 12, letterSpacing: 0.4, fontWeight: FontWeight.w400, color: Colors.black)),
      scaffoldBackgroundColor: Colors.white,
      appBarTheme: base.appBarTheme.copyWith(color: Colors.transparent, elevation: 0),
      tabBarTheme: base.tabBarTheme.copyWith(
        labelPadding: const EdgeInsets.symmetric(vertical: kPadding * 2),
      ),
      inputDecorationTheme: base.inputDecorationTheme.copyWith(border: const OutlineInputBorder(borderSide: BorderSide()), isDense: true),
      elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
        minimumSize: const Size(128, 44.0),
      ).copyWith(backgroundColor: MaterialStateProperty.resolveWith<Color?>((states) {
        if (states.contains(MaterialState.disabled)) {
          return Color(0xFF444444);
        }
      }))),
      filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(backgroundColor: kPrimaryLight, foregroundColor: Colors.white, minimumSize: const Size(110, 44.0)).copyWith(
              backgroundColor: MaterialStateProperty.resolveWith<Color?>((states) {
        if (states.contains(MaterialState.disabled)) {
          return Color(0xFF444444);
        }
      }))),
      chipTheme: ChipThemeData(
        showCheckmark: true,
        checkmarkColor: Colors.white,
        backgroundColor: Colors.transparent,
        side: MaterialStateBorderSide.resolveWith((states) {
          if (states.contains(MaterialState.selected)) {
            return const BorderSide(color: kPrimaryLight);
          }
          return BorderSide(color: base.colorScheme.outline); // Defer to default value on the theme or widget.
        }),
        selectedColor: kPrimaryLight,
        labelStyle: base.textTheme.bodyLarge?.copyWith(color: MaterialStateColor.resolveWith((states) {
          if (states.contains(MaterialState.selected)) {
            return Colors.white;
          }
          return Colors.black87;
        })),
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(20))),
      ),
      progressIndicatorTheme:
          ProgressIndicatorThemeData(color: kPrimaryLight, linearTrackColor: lightColorScheme.surfaceVariant, refreshBackgroundColor: Color(0xffeff0f8)),
      floatingActionButtonTheme: base.floatingActionButtonTheme
          .copyWith(elevation: 2, focusElevation: 0, hoverElevation: 0, highlightElevation: 0, disabledElevation: 0, backgroundColor: Color(0xff007bff)));
}

ThemeData _buildDarkTheme() {
  return ThemeData(colorScheme: darkColorScheme, textTheme: GoogleFonts.openSansTextTheme());
}
