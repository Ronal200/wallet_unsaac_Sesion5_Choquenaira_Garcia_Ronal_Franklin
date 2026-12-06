import 'package:wallet_unsaac/features/auth/domain/entities/auth_user.dart';

/// Textos derivados del usuario para la interfaz (Reto 2).
extension AuthUserLabels on AuthUser {
  /// Nombre para mostrar; si no hay, la parte local del correo.
  String get shownName {
    final name = displayName?.trim() ?? '';
    if (name.isNotEmpty) return name;

    final local = email.split('@').first.trim();
    return local.isEmpty ? 'Usuario' : local;
  }

  /// Inicial en mayúscula para el avatar.
  String get initial =>
      String.fromCharCode(shownName.runes.first).toUpperCase();
}
