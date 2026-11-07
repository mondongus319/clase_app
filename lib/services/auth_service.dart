import '../models/auth_session.dart';

/// Contrato para autenticación de profesores.
///
/// Sigue el mismo patrón que `AIService`/`WordService`: una interfaz,
/// una implementación simulada (`MockAuthService`) y una real
/// (`FirebaseAuthService`), elegida automáticamente según haya o no
/// configuración de Firebase — ver `AuthController._resolveDefaultAuthService`.
///
/// ── Por qué la app no usa el plugin `firebase_auth` ────────────────
/// Google marca el soporte de Firebase para Windows como "beta, no
/// pensado para producción, solo desarrollo local". Por eso
/// `FirebaseAuthService` habla directo por HTTP con la API REST de
/// Firebase Authentication (igual que `GeminiAIService` habla con la
/// API de Gemini), en vez de depender de ese plugin.
abstract class AuthService {
  Future<AuthSession> signUp({required String email, required String password});

  Future<AuthSession> signIn({required String email, required String password});

  /// Inicio de sesión con Google. Pendiente: requiere un flujo OAuth
  /// de escritorio (navegador + servidor local) que se construirá en
  /// un siguiente paso. Mientras tanto, la implementación real lanza
  /// [AuthServiceException] si se llama.
  Future<AuthSession> signInWithGoogle();

  /// Renueva la sesión usando un refreshToken guardado localmente, sin
  /// pedirle nada al profesor. Lanza [AuthServiceException] si el
  /// refreshToken ya no es válido (debe iniciar sesión de nuevo).
  Future<AuthSession> refresh(String refreshToken);
}

/// Implementación simulada de [AuthService]. No contacta ningún
/// servidor: simula una sesión válida para poder seguir probando el
/// resto de la app sin tener Firebase configurado todavía.
class MockAuthService implements AuthService {
  const MockAuthService();

  static const Duration _simulatedDelay = Duration(milliseconds: 600);

  @override
  Future<AuthSession> signUp({
    required String email,
    required String password,
  }) async {
    await Future.delayed(_simulatedDelay);
    return _session(email);
  }

  @override
  Future<AuthSession> signIn({
    required String email,
    required String password,
  }) async {
    await Future.delayed(_simulatedDelay);
    return _session(email);
  }

  @override
  Future<AuthSession> signInWithGoogle() async {
    await Future.delayed(_simulatedDelay);
    return _session('profesor@ejemplo.com');
  }

  @override
  Future<AuthSession> refresh(String refreshToken) async {
    await Future.delayed(_simulatedDelay);
    return _session('profesor@ejemplo.com');
  }

  AuthSession _session(String email) => AuthSession(
        uid: 'mock-uid',
        email: email,
        idToken: 'mock-id-token',
        refreshToken: 'mock-refresh-token',
        expiresAt: DateTime.now().add(const Duration(hours: 1)),
      );
}

/// Error de autenticación (credenciales inválidas, red, sesión
/// expirada, etc.), con un mensaje ya listo para mostrarle al
/// profesor.
class AuthServiceException implements Exception {
  const AuthServiceException(this.message);

  final String message;

  @override
  String toString() => message;
}
