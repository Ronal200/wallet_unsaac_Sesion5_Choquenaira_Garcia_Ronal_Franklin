import 'package:wallet_unsaac/features/auth/domain/failures/auth_failure.dart';

/// Reglas del nombre para mostrar (Reto 2).
///
/// Decisión sobre el nombre vacío: NO se guarda. Un nombre vacío o formado
/// solo por espacios se rechaza con [AuthFailureReason.invalidDisplayName] y
/// el usuario conserva el nombre anterior. Mientras no tenga nombre, la
/// interfaz muestra la parte local del correo.
abstract final class DisplayNameRules {
  static const int maxLength = 40;

  static final RegExp _spaces = RegExp(r'\s+');

  /// Recorta los extremos y colapsa los espacios repetidos.
  static String normalize(String raw) => raw.trim().replaceAll(_spaces, ' ');

  /// Devuelve el nombre normalizado o lanza [AuthException].
  static String validated(String raw) {
    final name = normalize(raw);

    if (name.isEmpty || name.length > maxLength) {
      throw const AuthException(
        AuthFailureReason.invalidDisplayName,
        AuthMessages.invalidDisplayName,
      );
    }

    return name;
  }
}
