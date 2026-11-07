/// Sesión de autenticación activa de un profesor: quién es y los
/// tokens necesarios para llamar al backend en su nombre.
///
/// `idToken` es de corta duración (típicamente 1 hora) y es lo que se
/// envía al backend en cada solicitud para identificar al profesor.
/// `refreshToken` no expira y es lo único que se guarda localmente
/// (ver `SessionStorageService`) para no pedir la contraseña cada vez
/// que se abre la app.
class AuthSession {
  final String uid;
  final String email;
  final String idToken;
  final String refreshToken;
  final DateTime expiresAt;

  const AuthSession({
    required this.uid,
    required this.email,
    required this.idToken,
    required this.refreshToken,
    required this.expiresAt,
  });

  bool get isExpired => DateTime.now().isAfter(expiresAt);
}
