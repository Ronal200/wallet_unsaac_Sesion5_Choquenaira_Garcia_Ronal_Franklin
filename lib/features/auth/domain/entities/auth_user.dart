
/// Entidad de dominio que representa al usuario autenticado.
///
/// No depende de Firebase ni de ningún SDK externo.
class AuthUser {
  const AuthUser({
    required this.uid,
    required this.email,
    this.displayName,
  });

  /// Identificador único del usuario.
  final String uid;

  /// Correo electrónico del usuario.
  final String email;

  /// Nombre visible del usuario (opcional).
  final String? displayName;

  /// Crea una copia del usuario modificando los campos indicados.
  AuthUser copyWith({
    String? uid,
    String? email,
    String? displayName,
  }) {
    return AuthUser(
      uid: uid ?? this.uid,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
    );
  }

  @override
  String toString() {
    return 'AuthUser(uid: $uid, email: $email, '
        'displayName: $displayName)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is AuthUser &&
            other.uid == uid &&
            other.email == email &&
            other.displayName == displayName;
  }

  @override
  int get hashCode =>
      Object.hash(uid, email, displayName);
}
