import 'package:flutter/material.dart';
import '../../models/auth_session.dart';
import '../../services/auth_service.dart';
import '../../services/firebase_auth_service.dart';
import '../../services/session_storage_service.dart';
import '../../utils/validators.dart';

/// Controla el estado de autenticación de toda la app: sesión activa,
/// formulario de inicio de sesión/registro, y restauración automática
/// de sesión al abrir la app (para no pedir la contraseña cada vez).
class AuthController extends ChangeNotifier {
  AuthController({
    AuthService? authService,
    SessionStorageService? sessionStorage,
  })  : _authService = authService ?? _resolveDefaultAuthService(),
        _sessionStorage = sessionStorage ?? const LocalSessionStorageService();

  /// Igual que con Gemini: si al compilar se pasó una Firebase Web API
  /// key (`--dart-define=FIREBASE_API_KEY=...` o
  /// `--dart-define-from-file=env.json`), se activa la autenticación
  /// real. Sin key configurada, la app sigue funcionando con
  /// MockAuthService, para poder probar el resto de la app sin tener
  /// Firebase listo todavía.
  static AuthService _resolveDefaultAuthService() {
    const String firebaseApiKey = String.fromEnvironment('FIREBASE_API_KEY');
    if (firebaseApiKey.isEmpty) {
      return const MockAuthService();
    }
    return FirebaseAuthService(apiKey: firebaseApiKey);
  }

  final AuthService _authService;
  final SessionStorageService _sessionStorage;

  final formKey = GlobalKey<FormState>();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  AuthSession? session;

  /// true mientras se intenta restaurar una sesión guardada al abrir
  /// la app. AuthGate muestra una pantalla de carga durante este
  /// tiempo en vez de la pantalla de inicio de sesión.
  bool isRestoringSession = true;

  bool isSubmitting = false;
  String? errorMessage;

  bool get isAuthenticated => session != null;

  String? validateEmail(String? value) => Validators.requiredEmail(value);

  String? validatePassword(String? value) =>
      Validators.minLength(value, 6, 'una contraseña');

  /// Se llama una sola vez al arrancar la app: si hay una sesión
  /// guardada localmente, intenta renovarla sin pedirle nada al
  /// profesor. Si el refreshToken ya no sirve, simplemente lo borra y
  /// deja que inicie sesión de nuevo (no es un error que deba
  /// mostrarse).
  Future<void> restoreSession() async {
    final StoredCredentials? stored = await _sessionStorage.load();
    if (stored == null) {
      isRestoringSession = false;
      notifyListeners();
      return;
    }

    try {
      final AuthSession renewed = await _authService.refresh(stored.refreshToken);
      session = AuthSession(
        uid: renewed.uid,
        email: stored.email,
        idToken: renewed.idToken,
        refreshToken: renewed.refreshToken,
        expiresAt: renewed.expiresAt,
      );
      await _sessionStorage.save(StoredCredentials(
        uid: session!.uid,
        email: session!.email,
        refreshToken: session!.refreshToken,
      ));
    } catch (_) {
      await _sessionStorage.clear();
    } finally {
      isRestoringSession = false;
      notifyListeners();
    }
  }

  /// Envía el formulario de inicio de sesión o registro, según
  /// [isSignUp].
  Future<void> submit({required bool isSignUp}) async {
    if (!(formKey.currentState?.validate() ?? false)) return;

    isSubmitting = true;
    errorMessage = null;
    notifyListeners();

    try {
      final String email = emailController.text.trim();
      final String password = passwordController.text;
      final AuthSession result = isSignUp
          ? await _authService.signUp(email: email, password: password)
          : await _authService.signIn(email: email, password: password);

      session = result;
      await _sessionStorage.save(StoredCredentials(
        uid: result.uid,
        email: result.email,
        refreshToken: result.refreshToken,
      ));
    } on AuthServiceException catch (e) {
      errorMessage = e.message;
    } catch (_) {
      errorMessage = 'No se pudo completar la operación. Inténtalo de nuevo.';
    } finally {
      isSubmitting = false;
      notifyListeners();
    }
  }

  /// Devuelve un idToken vigente para llamar al backend (por ejemplo,
  /// la Cloud Function `generatePlan`), renovándolo primero si ya
  /// expiró — los idToken de Firebase duran típicamente 1 hora, y una
  /// sesión de escritorio puede quedar abierta mucho más que eso.
  ///
  /// Lanza [AuthServiceException] si no hay sesión activa, o si la
  /// renovación falla (por ejemplo, el refreshToken ya no es válido;
  /// en ese caso el profesor debe iniciar sesión de nuevo).
  Future<String> getValidIdToken() async {
    final AuthSession? current = session;
    if (current == null) {
      throw const AuthServiceException('No has iniciado sesión.');
    }
    if (!current.isExpired) {
      return current.idToken;
    }

    final AuthSession renewed = await _authService.refresh(current.refreshToken);
    session = AuthSession(
      uid: renewed.uid,
      email: current.email,
      idToken: renewed.idToken,
      refreshToken: renewed.refreshToken,
      expiresAt: renewed.expiresAt,
    );
    await _sessionStorage.save(StoredCredentials(
      uid: session!.uid,
      email: session!.email,
      refreshToken: session!.refreshToken,
    ));
    notifyListeners();
    return session!.idToken;
  }

  Future<void> signOut() async {
    session = null;
    emailController.clear();
    passwordController.clear();
    errorMessage = null;
    await _sessionStorage.clear();
    notifyListeners();
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }
}
