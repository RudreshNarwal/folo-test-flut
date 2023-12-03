import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'color_schemes.g.dart';
import 'constants.dart';

final ThemeData kLightTheme = _buildLightTheme();
final ThemeData kDarkTheme = _buildDarkTheme();

ThemeData _buildLightTheme() {
  final base = ThemeData.light().copyWith(useMaterial3: false, colorScheme: lightColorScheme, textTheme: GoogleFonts.interTextTheme());
  return base.copyWith(
      appBarTheme: base.appBarTheme.copyWith(color: Colors.transparent, elevation: 0),
      tabBarTheme: base.tabBarTheme.copyWith(
        labelPadding: const EdgeInsets.symmetric(vertical: kPadding * 2),
      ),
      inputDecorationTheme: base.inputDecorationTheme.copyWith(border: const OutlineInputBorder()),
      filledButtonTheme: FilledButtonThemeData(
          style: ButtonStyle(
              padding: MaterialStateProperty.all<EdgeInsets>(const EdgeInsets.symmetric(vertical: kButtonVerticalPadding, horizontal: 16.0)),
              shape: MaterialStateProperty.all<OutlinedBorder>(const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(kButtonRadius)))))),
      floatingActionButtonTheme:
          base.floatingActionButtonTheme.copyWith(elevation: 0, focusElevation: 0, hoverElevation: 0, highlightElevation: 0, disabledElevation: 0));
}

ThemeData _buildDarkTheme() {
  return ThemeData(useMaterial3: false, colorScheme: darkColorScheme, textTheme: GoogleFonts.interTextTheme());
}
