import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/constants/app_preferences.dart';
import '../../../../core/utilities/globals.dart';
import '../base/base_cubit_state.dart';

part 'theme_state.dart';

class ThemeCubit extends Cubit<ThemeState> {
  ThemeCubit(ThemeMode themeMode) : super(ThemeInitial(themeMode: themeMode));

  final _pref = getIt.get<SharedPreferencesWithCache>();

  Future<void> setThemeMode(bool isDarkMode) async {
    final themeMode = (isDarkMode) ? ThemeMode.dark : ThemeMode.light;
    await _pref.setBool(AppPreferences.isDarkMode, isDarkMode);
    emit(ThemeChanged(themeMode: themeMode));
  }

  Future<void> toggleThemeMode() async {
    final isDarkMode = (state.themeMode == ThemeMode.dark);
    final themeMode = (isDarkMode) ? ThemeMode.light : ThemeMode.dark;
    await _pref.setBool(AppPreferences.isDarkMode, !isDarkMode);
    emit(ThemeChanged(themeMode: themeMode));
  }

  static Future<ThemeCubit> init() async {
    final ThemeMode themeMode;
    final pref = getIt.get<SharedPreferencesWithCache>();
    var isDarkMode = pref.getBool(AppPreferences.isDarkMode);
    if (isDarkMode == null) {
      isDarkMode = false;
      await pref.setBool(AppPreferences.isDarkMode, isDarkMode);
    }
    themeMode = (isDarkMode) ? ThemeMode.dark : ThemeMode.light;
    return ThemeCubit(themeMode);
  }
}
