/// Motivos de fallo que la interfaz puede distinguir.
enum AuthFailureReason {
  invalidEmail,
  invalidCredentials,
  userDisabled,
  emailAlreadyInUse,
  weakPassword,
  operationNotAllowed,
  tooManyRequests,
  network,
  sessionExpired,
  invalidDisplayName,
  unknown,
}

/// Excepción de dominio de autenticación.
///
/// La capa de datos traduce los códigos del SDK a un motivo
/// y a un mensaje estable. El bloc nunca muestra el código
/// original de Firebase.
class AuthException implements Exception {
  const AuthException(this.reason, this.message);

  final AuthFailureReason reason;
  final String message;

  @override
  String toString() => 'AuthException(${reason.name}): $message';
}

/// Mensajes estables para el usuario.
abstract final class AuthMessages {
  static const String invalidEmail = 'El correo no tiene un formato válido.';

  static const String invalidCredentials = 'Correo o contraseña incorrectos.';

  static const String userDisabled =
      'Esta cuenta está deshabilitada. Contacta al administrador.';

  static const String emailAlreadyInUse =
      'Ya existe una cuenta con este correo.';

  static const String weakPassword =
      'La contraseña es demasiado débil. Usa al menos 6 caracteres.';

  static const String operationNotAllowed =
      'El acceso con correo y contraseña no está habilitado en Firebase.';

  static const String tooManyRequests =
      'Demasiados intentos. Espera unos minutos y vuelve a intentarlo.';

  static const String network =
      'No se pudo conectar. Revisa tu conexión a Internet.';

  /// Reto 3: la sesión terminó sin que el usuario la cerrara.
  static const String sessionExpired =
      'Tu sesión expiró. Vuelve a iniciar sesión para continuar.';

  /// Reto 2: el nombre llegó vacío o demasiado largo al repositorio.
  static const String invalidDisplayName =
      'Escribe un nombre de entre 1 y 40 caracteres.';

  /// Reto 1: mensaje genérico, idéntico exista o no la cuenta.
  static const String passwordResetSent =
      'Si el correo está registrado, recibirás un enlace para '
      'restablecer tu contraseña.';

  static const String unknown =
      'Ocurrió un error inesperado. Inténtalo de nuevo.';

  static String forReason(AuthFailureReason reason) => switch (reason) {
        AuthFailureReason.invalidEmail => invalidEmail,
        AuthFailureReason.invalidCredentials => invalidCredentials,
        AuthFailureReason.userDisabled => userDisabled,
        AuthFailureReason.emailAlreadyInUse => emailAlreadyInUse,
        AuthFailureReason.weakPassword => weakPassword,
        AuthFailureReason.operationNotAllowed => operationNotAllowed,
        AuthFailureReason.tooManyRequests => tooManyRequests,
        AuthFailureReason.network => network,
        AuthFailureReason.sessionExpired => sessionExpired,
        AuthFailureReason.invalidDisplayName => invalidDisplayName,
        AuthFailureReason.unknown => unknown,
      };
}
