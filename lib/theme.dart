import 'package:flutter/material.dart';

class AppColors {
  static const Color bg = Color(0xFF07060B);
  static const Color surface = Color(0xFF13111C);
  static const Color surface2 = Color(0xFF1C1929);
  static const Color border = Color(0xFF2A2540);
  static const Color purple = Color(0xFF8B5CF6);
  static const Color purpleDeep = Color(0xFF7C3AED);
  static const Color purpleLight = Color(0xFFC4B5FD);
  static const Color magenta = Color(0xFFC026D3);
  static const Color textPrimary = Color(0xFFF5F3FF);
  static const Color textMuted = Color(0xFF9C95B8);
  static const Color danger = Color(0xFFF43F5E);
  static const Color success = Color(0xFF34D399);

  static const LinearGradient gradient = LinearGradient(
    colors: [purpleDeep, magenta],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

ThemeData buildTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: AppColors.purple,
    brightness: Brightness.dark,
  ).copyWith(
    primary: AppColors.purple,
    onPrimary: Colors.white,
    secondary: AppColors.magenta,
    surface: AppColors.surface,
    onSurface: AppColors.textPrimary,
    error: AppColors.danger,
  );

  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.bg,
    splashFactory: InkRipple.splashFactory,
    snackBarTheme: SnackBarThemeData(
      backgroundColor: AppColors.surface2,
      contentTextStyle: const TextStyle(color: AppColors.textPrimary),
      actionTextColor: AppColors.purpleLight,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.surface2,
      hintStyle: const TextStyle(color: AppColors.textMuted),
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.purple, width: 1.6),
      ),
    ),
  );
}

/// Dark purple theme for the date and time picker dialogs.
Widget pickerTheme(BuildContext context, Widget? child) {
  return Theme(
    data: Theme.of(context).copyWith(
      colorScheme: const ColorScheme.dark(
        primary: AppColors.purple,
        onPrimary: Colors.white,
        secondary: AppColors.magenta,
        surface: AppColors.surface,
        onSurface: AppColors.textPrimary,
      ),
    ),
    child: child ?? const SizedBox.shrink(),
  );
}
