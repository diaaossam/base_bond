import 'package:bond/config/theme/theme_helper.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/enum/language.dart';
import '../../core/utils/app_strings.dart';
import 'color_scheme.dart';

class ThemeManger {
  static ThemeData appTheme({required Language language}) {
    final scheme = AppColorScheme.light;
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: scheme.surface,
      textTheme: TextTheme(
        bodyMedium: TextStyle(color: scheme.onSurface),
        headlineMedium: TextStyle(color: scheme.shadow),
        titleLarge: TextStyle(
          color: scheme.onSurface,
          fontWeight: FontWeight.w700,
          fontSize: 22,
          letterSpacing: -0.3,
        ),
        titleMedium: TextStyle(
          color: scheme.onSurface,
          fontWeight: FontWeight.w600,
          fontSize: 16,
        ),
        bodySmall: TextStyle(
          color: scheme.onSurfaceVariant,
          fontWeight: FontWeight.w400,
          fontSize: 13,
        ),
      ),
      cardTheme: CardThemeData(
        color: scheme.surfaceContainer,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(ThemeHelper.cardRadius),
        ),
        shadowColor: scheme.shadow.withValues(alpha: 0.08),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        centerTitle: true,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        iconTheme: IconThemeData(color: scheme.shadow),
        actionsIconTheme: IconThemeData(color: scheme.shadow),
        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarBrightness: Brightness.light,
          statusBarIconBrightness: Brightness.dark,
          systemNavigationBarIconBrightness: Brightness.dark,
          statusBarColor: Colors.transparent,
        ),
      ),
      fontFamily: language == Language.english
          ? AppStrings.englishFont
          : AppStrings.arabicFont,
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainer,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: ThemeHelper().buildBorder(),
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide(color: scheme.outline),
          borderRadius: BorderRadius.circular(ThemeHelper.inputRadius),
        ),
        disabledBorder: OutlineInputBorder(
          borderSide: BorderSide(color: scheme.outline),
          borderRadius: BorderRadius.circular(ThemeHelper.inputRadius),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: BorderSide(color: scheme.primary, width: 1.5),
          borderRadius: BorderRadius.circular(ThemeHelper.inputRadius),
        ),
        errorBorder: OutlineInputBorder(
          borderSide: BorderSide(color: scheme.error, width: 1.5),
          borderRadius: BorderRadius.circular(ThemeHelper.inputRadius),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderSide: BorderSide(color: scheme.error, width: 1.5),
          borderRadius: BorderRadius.circular(ThemeHelper.inputRadius),
        ),
        floatingLabelBehavior: FloatingLabelBehavior.auto,
        hintStyle: TextStyle(
          color: scheme.onSurfaceVariant,
          fontWeight: FontWeight.w400,
        ),
        labelStyle: TextStyle(
          color: scheme.onSurfaceVariant,
          fontWeight: FontWeight.w500,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(ThemeHelper.buttonRadius),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: scheme.primary,
          side: BorderSide(color: scheme.primary, width: 1.5),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(ThemeHelper.buttonRadius),
          ),
        ),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        type: BottomNavigationBarType.fixed,
        showSelectedLabels: true,
        backgroundColor: scheme.surfaceContainer,
        showUnselectedLabels: true,
        elevation: 0,
        selectedLabelStyle: TextStyle(
          fontWeight: FontWeight.w600,
          color: scheme.primary,
          fontSize: 11,
        ),
        unselectedLabelStyle: TextStyle(
          fontWeight: FontWeight.w500,
          color: scheme.shadow,
          fontSize: 11,
        ),
        selectedItemColor: scheme.primary,
        unselectedItemColor: scheme.shadow,
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateColor.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return scheme.primary;
          }
          return Colors.transparent;
        }),
      ),
      primaryColor: scheme.primary,
      colorScheme: scheme,
    );
  }

  static ThemeData blackTheme({required Language language}) {
    final scheme = AppColorScheme.dark;
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: scheme.surface,
      textTheme: TextTheme(
        bodyMedium: TextStyle(color: scheme.onSurface),
        headlineMedium: TextStyle(color: scheme.shadow),
        titleLarge: TextStyle(
          color: scheme.onSurface,
          fontWeight: FontWeight.w700,
          fontSize: 22,
          letterSpacing: -0.3,
        ),
        titleMedium: TextStyle(
          color: scheme.onSurface,
          fontWeight: FontWeight.w600,
          fontSize: 16,
        ),
        bodySmall: TextStyle(
          color: scheme.onSurfaceVariant,
          fontWeight: FontWeight.w400,
          fontSize: 13,
        ),
      ),
      cardTheme: CardThemeData(
        color: scheme.surfaceContainer,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(ThemeHelper.cardRadius),
        ),
        shadowColor: Colors.black.withValues(alpha: 0.35),
      ),
      appBarTheme: AppBarTheme(
        elevation: 0,
        scrolledUnderElevation: 0.5,
        backgroundColor: scheme.surface,
        centerTitle: true,
        iconTheme: IconThemeData(color: scheme.shadow),
        actionsIconTheme: IconThemeData(color: scheme.shadow),
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarBrightness: Brightness.dark,
          statusBarIconBrightness: Brightness.light,
          statusBarColor: Colors.transparent,
        ),
      ),
      fontFamily: language == Language.english
          ? AppStrings.englishFont
          : AppStrings.arabicFont,
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerHighest,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: ThemeHelper().buildBorder(),
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide(color: scheme.outline),
          borderRadius: BorderRadius.circular(ThemeHelper.inputRadius),
        ),
        disabledBorder: OutlineInputBorder(
          borderSide: BorderSide(color: scheme.outline),
          borderRadius: BorderRadius.circular(ThemeHelper.inputRadius),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: BorderSide(color: scheme.primary, width: 1.5),
          borderRadius: BorderRadius.circular(ThemeHelper.inputRadius),
        ),
        errorBorder: OutlineInputBorder(
          borderSide: BorderSide(color: scheme.error, width: 1.5),
          borderRadius: BorderRadius.circular(ThemeHelper.inputRadius),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderSide: BorderSide(color: scheme.error, width: 1.5),
          borderRadius: BorderRadius.circular(ThemeHelper.inputRadius),
        ),
        floatingLabelBehavior: FloatingLabelBehavior.auto,
        hintStyle: TextStyle(
          color: scheme.onSurfaceVariant,
          fontWeight: FontWeight.w400,
        ),
        labelStyle: TextStyle(
          color: scheme.onSurfaceVariant,
          fontWeight: FontWeight.w500,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(ThemeHelper.buttonRadius),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: scheme.primary,
          side: BorderSide(color: scheme.primary, width: 1.5),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(ThemeHelper.buttonRadius),
          ),
        ),
      ),
      primaryColor: scheme.primary,
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        elevation: 0,
        backgroundColor: scheme.surfaceContainer,
        type: BottomNavigationBarType.fixed,
        showSelectedLabels: true,
        showUnselectedLabels: true,
        selectedItemColor: scheme.primary,
        unselectedItemColor: scheme.shadow,
        selectedLabelStyle: TextStyle(
          fontWeight: FontWeight.w600,
          color: scheme.primary,
          fontSize: 11,
        ),
        unselectedLabelStyle: TextStyle(
          fontWeight: FontWeight.w500,
          color: scheme.shadow,
          fontSize: 11,
        ),
      ),
      colorScheme: scheme,
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateColor.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return scheme.primary;
          }
          return Colors.transparent;
        }),
      ),
    );
  }
}
