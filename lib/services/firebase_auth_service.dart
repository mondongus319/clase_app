import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/auth_session.dart';
import 'auth_service.dart';

/// Implementación real de [AuthService], hablando directo por HTTP con
/// la API REST de Firebase Authentication / Identity Platform
/// (https://firebase.google.com/docs/reference/rest/auth).
///
/// ── Cómo activarla ──────────────────────────────────────────────
/// 1. Crea un proyecto en https://console.firebase.google.com y activa
///    "Authentication" → método "Correo electrónico/contraseña".
/// 2. En Configuración del proyecto → General, copia la "Clave de API
///    Web" (Web API key).
/// 3. Guárdala en tu `env.json` local (el mismo archivo de
///    `GEMINI_API_KEY`, ya excluido en `.gitignore`):
///      { "GEMINI_API_KEY": "...", "FIREBASE_API_KEY": "tu_web_api_key" }
/// 4. Ejecuta como siempre:
///      flutter run -d windows --dart-define-from-file=env.json
///
/// A pesar del nombre, la Web API key de Firebase NO es secreta:
/// Firebase está diseñado para que esta key viaje en clientes públicos
/// (apps móviles, de escritorio, web). La seguridad real la dan las
/// reglas de Firestore y la verificación de tokens en el backend, no
/// ocultar esta key — por eso es seguro compilarla en el .exe, a
/// diferencia de la de Gemini.
class FirebaseAuthService implements AuthService {
  FirebaseAuthService({
    required String apiKey,
    http.Client? httpClient,
  })  : _apiKey = apiKey,
        _httpClient = httpClient ?? http.Client();

  static const String _identityBaseUrl =
      'https://identitytoolkit.googleapis.com/v1/accounts';
  static const String _tokenUrl =
      'https://securetoken.googleapis.com/v1/token';

  final String _apiKey;
  final http.Client _httpClient;

  @override
  Future<AuthSession> signUp({
    required String email,
    required String password,
  }) {
    return _identityRequest('$_identityBaseUrl:signUp', {
      'email': email,
      'password': password,
      'returnSecureToken': true,
    });
  }

  @override
  Future<AuthSession> signIn({
    required String email,
    required String password,
  }) {
    return _identityRequest('$_identityBaseUrl:signInWithPassword', {
      'email': email,
      'password': password,
      'returnSecureToken': true,
    });
  }

  @override
  Future<AuthSession> signInWithGoogle() {
    throw const AuthServiceException(
      'El inicio de sesión con Google todavía no está disponible en '
      'esta versión. Usa correo y contraseña mientras tanto.',
    );
  }

  @override
  Future<AuthSession> refresh(String refreshToken) async {
    final http.Response response;
    try {
      response = await _httpClient.post(
        Uri.parse('$_tokenUrl?key=$_apiKey'),
        headers: const {
          'Content-Type': 'application/x-www-form-urlencoded',
        },
        body: {
          'grant_type': 'refresh_token',
          'refresh_token': refreshToken,
        },
      );
    } on Exception catch (e) {
      throw AuthServiceException('No se pudo renovar la sesión: $e');
    }

    if (response.statusCode != 200) {
      throw const AuthServiceException(
        'Tu sesión expiró. Vuelve a iniciar sesión.',
      );
    }

    final Map<String, dynamic> decoded =
        jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;

    // Este endpoint no devuelve el correo (solo signUp/signInWithPassword
    // lo hacen); AuthController conserva el correo guardado localmente
    // al restaurar la sesión.
    return AuthSession(
      uid: decoded['user_id'] as String,
      email: '',
      idToken: decoded['id_token'] as String,
      refreshToken: decoded['refresh_token'] as String,
      expiresAt: _expiryFrom(decoded['expires_in'] as String),
    );
  }

  Future<AuthSession> _identityRequest(
    String url,
    Map<String, dynamic> body,
  ) async {
    final http.Response response;
    try {
      response = await _httpClient.post(
        Uri.parse('$url?key=$_apiKey'),
        headers: const {'Content-Type': 'application/json'},
        body: jsonEncode(body),
      );
    } on Exception catch (e) {
      throw AuthServiceException('No se pudo contactar el servidor: $e');
    }

    final Map<String, dynamic> decoded =
        jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;

    if (response.statusCode != 200) {
      throw AuthServiceException(_friendlyError(decoded));
    }

    return AuthSession(
      uid: decoded['localId'] as String,
      email: decoded['email'] as String,
      idToken: decoded['idToken'] as String,
      refreshToken: decoded['refreshToken'] as String,
      expiresAt: _expiryFrom(decoded['expiresIn'] as String),
    );
  }

  DateTime _expiryFrom(String expiresInSeconds) {
    final int seconds = int.tryParse(expiresInSeconds) ?? 3600;
    return DateTime.now().add(Duration(seconds: seconds));
  }

  /// Traduce los códigos de error que devuelve Firebase (en inglés,
  /// pensados para desarrolladores) a mensajes claros en español para
  /// el profesor.
  String _friendlyError(Map<String, dynamic> decoded) {
    final String code =
        (decoded['error']?['message'] as String?) ?? 'UNKNOWN_ERROR';

    if (code.startsWith('EMAIL_EXISTS')) {
      return 'Ya existe una cuenta con este correo. Inicia sesión en vez de crear una nueva.';
    }
    if (code.startsWith('EMAIL_NOT_FOUND') ||
        code.startsWith('INVALID_LOGIN_CREDENTIALS') ||
        code.startsWith('INVALID_PASSWORD')) {
      return 'Correo o contraseña incorrectos.';
    }
    if (code.startsWith('WEAK_PASSWORD')) {
      return 'La contraseña debe tener al menos 6 caracteres.';
    }
    if (code.startsWith('INVALID_EMAIL')) {
      return 'El correo ingresado no es válido.';
    }
    if (code.startsWith('TOO_MANY_ATTEMPTS_TRY_LATER')) {
      return 'Demasiados intentos. Espera un momento antes de volver a intentarlo.';
    }
    return 'No se pudo completar la operación ($code).';
  }
}
