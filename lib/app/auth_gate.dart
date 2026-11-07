import 'package:flutter/material.dart';
import 'app_shell.dart';
import '../screens/auth/auth_controller.dart';
import '../screens/auth/auth_screen.dart';

/// Decide qué mostrar según el estado de autenticación:
/// - Una pantalla de carga mientras se intenta restaurar la sesión
///   guardada localmente (ver `AuthController.restoreSession`).
/// - La pantalla de inicio de sesión/registro si no hay sesión.
/// - El resto de la app (`AppShell`) si el profesor ya inició sesión.
class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  late final AuthController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AuthController();
    _controller.restoreSession();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        if (_controller.isRestoringSession) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (!_controller.isAuthenticated) {
          return AuthScreen(controller: _controller);
        }
        return AppShell(authController: _controller);
      },
    );
  }
}
