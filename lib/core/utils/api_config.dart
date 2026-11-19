import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../enum/language.dart';
import 'app_strings.dart';

class ApiConfig {
  static final ValueNotifier<int> changes = ValueNotifier(0);
  static late Language? language;
  static late bool? isGuest;
  static late ThemeMode? themeMode;
  static late String? userToken;

  Future<void> init() async {
    SharedPreferences sharedPreferences = await SharedPreferences.getInstance();
    isGuest = sharedPreferences.getBool(AppStrings.isGuest) ?? true;
    String mode =
        sharedPreferences.getString(AppStrings.theme) ?? AppStrings.light;
    userToken = sharedPreferences.getString(AppStrings.userToken);
    String stringLanguage =
        sharedPreferences.getString(AppStrings.locale) ?? AppStrings.arabicCode;
    language = handleLanguageByString(code: stringLanguage);
    themeMode = mode == AppStrings.light ? ThemeMode.light : ThemeMode.dark;
    changes.value++;
  }
}
