import 'package:flutter/material.dart';
import 'App_constants.dart';

final ThemeData swatTheme = ThemeData(
  brightness: Brightness.dark,
  scaffoldBackgroundColor: dark,

  colorScheme: ColorScheme.fromSeed(
    seedColor: gold,
    brightness: Brightness.dark,
  ),

  appBarTheme: const AppBarTheme(
    backgroundColor: dark,
    foregroundColor: white,
    elevation: 0,
  ),

  cardTheme: const CardThemeData(
    color: cardColor,
    elevation: 0,
  ),

  useMaterial3: true,
);
