import 'package:flutter/material.dart';
import 'package:folomoney/config/colors.dart';
import 'package:google_fonts/google_fonts.dart';

import 'color_schemes.g.dart';
import 'constants.dart';

final ThemeData kLightTheme = _buildLightTheme();
final ThemeData kDarkTheme = _buildDarkTheme();

ThemeData _buildLightTheme() {
  final base =
      ThemeData.light().copyWith(colorScheme: lightColorScheme, textTheme: GoogleFonts.openSansTextTheme());
  return base.copyWith(
      scaffoldBackgroundColor: Colors.white,
      appBarTheme: base.appBarTheme.copyWith(color: Colors.transparent, elevation: 0),
      tabBarTheme: base.tabBarTheme.copyWith(
        labelPadding: const EdgeInsets.symmetric(vertical: kPadding * 2),
      ),
      inputDecorationTheme: base.inputDecorationTheme.copyWith(
          border: const OutlineInputBorder(borderSide: BorderSide()),
          isDense: true),
      elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
        minimumSize: const Size(128, 44.0),
      ).copyWith(backgroundColor: MaterialStateProperty.resolveWith<Color?>((states) {
        if (states.contains(MaterialState.disabled)) {
          return Color(0xFF444444);
        }
      }))),
      filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
                  backgroundColor: kPrimaryLight, foregroundColor: Colors.white, minimumSize: const Size(110, 44.0))
              .copyWith(backgroundColor: MaterialStateProperty.resolveWith<Color?>((states) {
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
      progressIndicatorTheme: ProgressIndicatorThemeData(color: kPrimaryLight, refreshBackgroundColor: Color(0xffeff0f8)),
      floatingActionButtonTheme: base.floatingActionButtonTheme
          .copyWith(elevation: 2, focusElevation: 0, hoverElevation: 0, highlightElevation: 0, disabledElevation: 0, backgroundColor: Color(0xff007bff)));
}

ThemeData _buildDarkTheme() {
  return ThemeData(colorScheme: darkColorScheme, textTheme: GoogleFonts.openSansTextTheme());
}
