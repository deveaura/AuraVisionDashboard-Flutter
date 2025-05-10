import 'package:flutter/material.dart';

import 'app_colors.dart';

class AppTheme {
  static const String cairo = "Cairo";
  static const String candal = "Candal";

  static const String assetPath =
      "assets/fonts/Cairo-VariableFont_slnt,wght.ttf";

  static ThemeData _theme(Locale locale) {
    return ThemeData(fontFamily: cairo, useMaterial3: true);
  }

  static ThemeData lightTheme(Locale locale) => _theme(locale).copyWith(
    brightness: Brightness.light,
    scaffoldBackgroundColor: AppColors.whiteColor,
    colorScheme: lightColorScheme,
  );

  static final ColorScheme lightColorScheme = ColorScheme.fromSeed(
    seedColor: AppColors.whiteColor,
    brightness: Brightness.light,
  ).copyWith(
    surface: AppColors.whiteColor,
    surfaceContainer: AppColors.whiteColor,
    surfaceContainerHigh: AppColors.offWhiteColor,
    onSurface: AppColors.blackColor,
    onSurfaceVariant: AppColors.blackColor,
    primary: AppColors.yellowColor,
    onPrimary: AppColors.whiteColor,
    primaryContainer: AppColors.lightGreyColor,
    onPrimaryContainer: AppColors.blackColor,
    outline: AppColors.lightGreyColor,
  );

  static ThemeData darkTheme(Locale locale) => _theme(locale).copyWith(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: AppColors.blackColor,
    colorScheme: darkColorScheme,
  );

  static final ColorScheme darkColorScheme = ColorScheme.fromSeed(
    seedColor: AppColors.blackColor,
    brightness: Brightness.dark,
  ).copyWith(
    surface: AppColors.blackColor,
    surfaceContainer: AppColors.greyColor,
    surfaceContainerHigh: AppColors.darkGreyColor,
    onSurface: AppColors.offWhiteColor,
    onSurfaceVariant: AppColors.offWhiteColor,
    primary: AppColors.yellowColor,
    onPrimary: AppColors.whiteColor,
    primaryContainer: AppColors.nevadaColor,
    onPrimaryContainer: AppColors.offWhiteColor,
    onSecondary: AppColors.offWhiteColor,
    outline: AppColors.lightGreyColor,
  );
}
