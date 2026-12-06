
import 'package:flutter/material.dart';

/// Tema visual de Wallet UNSAAC.
abstract final class AppTheme {
  static const Color seed = Color(0xFF7A1F2B);

  static ThemeData light({
    Color seedColor = seed,
  }) {
    return _build(Brightness.light, seedColor);
  }

  static ThemeData dark({
    Color seedColor = seed,
  }) {
    return _build(Brightness.dark, seedColor);
  }

  static ThemeData _build(
    Brightness brightness,
    Color seedColor,
  ) {
    final scheme = ColorScheme.fromSeed(
      seedColor: seedColor,
      brightness: brightness,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 1,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: scheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
