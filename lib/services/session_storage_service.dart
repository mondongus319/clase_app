import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

/// Datos mínimos que se guardan localmente para restaurar la sesión
/// sin volver a pedir la contraseña. Deliberadamente NO incluye el
/// idToken (expira en minutos, no vale la pena guardarlo) — solo lo
/// necesario para pedir uno nuevo con `AuthService.refresh`.
class StoredCredentials {
  final String uid;
  final String email;
  final String refreshToken;

  const StoredCredentials({
    required this.uid,
    required this.email,
    required this.refreshToken,
  });
}

abstract class SessionStorageService {
  Future<void> save(StoredCredentials credentials);
  Future<StoredCredentials?> load();
  Future<void> clear();
}

/// Guarda la sesión en un archivo dentro de la carpeta de datos de la
/// app (mismo patrón que `LocalTemplateStorageService`), protegido por
/// los permisos del usuario de Windows.
///
/// ── Nota de seguridad ───────────────────────────────────────────
/// Este archivo no está cifrado. Es consistente con cómo esta app ya
/// guarda otros datos locales (la plantilla institucional), pero un
/// refreshToken es más sensible que una plantilla de Word. Si más
/// adelante se quiere un nivel de protección mayor, se puede migrar a
/// un paquete de almacenamiento seguro (ej. `flutter_secure_storage`,
/// que usa el Administrador de credenciales de Windows) sin tocar el
/// resto de la app, porque todo el código depende solo de esta
/// interfaz, nunca de cómo se guarda por dentro.
class LocalSessionStorageService implements SessionStorageService {
  const LocalSessionStorageService();

  static const String _fileName = 'session.json';

  Future<File> _file() async {
    final dir = await getApplicationSupportDirectory();
    return File('${dir.path}${Platform.pathSeparator}$_fileName');
  }

  @override
  Future<void> save(StoredCredentials credentials) async {
    final file = await _file();
    await file.writeAsString(jsonEncode({
      'uid': credentials.uid,
      'email': credentials.email,
      'refreshToken': credentials.refreshToken,
    }));
  }

  @override
  Future<StoredCredentials?> load() async {
    final file = await _file();
    if (!await file.exists()) return null;

    try {
      final Map<String, dynamic> decoded =
          jsonDecode(await file.readAsString()) as Map<String, dynamic>;
      return StoredCredentials(
        uid: decoded['uid'] as String,
        email: decoded['email'] as String,
        refreshToken: decoded['refreshToken'] as String,
      );
    } catch (_) {
      // Archivo corrupto o de un formato antiguo: se trata como si no
      // hubiera sesión guardada, en vez de tumbar la app al abrir.
      return null;
    }
  }

  @override
  Future<void> clear() async {
    final file = await _file();
    if (await file.exists()) {
      await file.delete();
    }
  }
}
