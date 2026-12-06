
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_unsaac/core/theme/app_theme.dart';

void main() {
  group('AppTheme - Color semilla configurable', () {
    test('El tema claro utiliza correctamente el color semilla', () {
      const seed = Color(0xFF1565C0);

      final theme = AppTheme.light(seedColor: seed);

      final expectedScheme = ColorScheme.fromSeed(
        seedColor: seed,
        brightness: Brightness.light,
      );

      expect(
        theme.colorScheme.primary,
        expectedScheme.primary,
      );

      expect(
        theme.brightness,
        Brightness.light,
      );
    });

    test('El tema oscuro utiliza correctamente el color semilla', () {
      const seed = Color(0xFF2E7D32);

      final theme = AppTheme.dark(seedColor: seed);

      final expectedScheme = ColorScheme.fromSeed(
        seedColor: seed,
        brightness: Brightness.dark,
      );

      expect(
        theme.colorScheme.primary,
        expectedScheme.primary,
      );

      expect(
        theme.brightness,
        Brightness.dark,
      );
    });

    test('El tema utiliza granate como color predeterminado', () {
      final theme = AppTheme.light();

      final expectedScheme = ColorScheme.fromSeed(
        seedColor: const Color(0xFF7A1F2B),
        brightness: Brightness.light,
      );

      expect(
        theme.colorScheme.primary,
        expectedScheme.primary,
      );
    });
  });
}
