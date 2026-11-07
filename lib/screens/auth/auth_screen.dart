import 'package:flutter/material.dart';
import 'auth_controller.dart';
import '../../utils/constants.dart';
import '../../widgets/form/labeled_form_field.dart';
import '../../widgets/buttons/primary_action_button.dart';
import '../../widgets/buttons/outline_action_button.dart';

/// Pantalla de inicio de sesión / registro. AuthGate la muestra en vez
/// de AppShell mientras no haya una sesión activa.
class AuthScreen extends StatefulWidget {
  final AuthController controller;

  const AuthScreen({super.key, required this.controller});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool _isSignUp = false;

  Future<void> _handleSubmit() async {
    await widget.controller.submit(isSignUp: _isSignUp);
  }

  void _toggleMode() {
    setState(() => _isSignUp = !_isSignUp);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ListenableBuilder(
              listenable: widget.controller,
              builder: (context, _) => _buildCard(context, widget.controller),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCard(BuildContext context, AuthController controller) {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Form(
        key: controller.formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildBrand(context),
            const SizedBox(height: 24),
            Text(
              _isSignUp ? 'Crea tu cuenta' : 'Inicia sesión',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 6),
            Text(
              _isSignUp
                  ? 'Crea una cuenta para guardar tus planes y tu suscripción.'
                  : 'Ingresa con tu correo y contraseña.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 20),

            LabeledFormField(
              label: 'Correo',
              icon: Icons.email_outlined,
              controller: controller.emailController,
              hintText: 'tucorreo@colegio.edu.co',
              keyboardType: TextInputType.emailAddress,
              validator: controller.validateEmail,
            ),
            const SizedBox(height: 16),
            LabeledFormField(
              label: 'Contraseña',
              icon: Icons.lock_outline,
              controller: controller.passwordController,
              hintText: '••••••••',
              validator: controller.validatePassword,
            ),

            if (controller.errorMessage != null) ...[
              const SizedBox(height: 12),
              Text(
                controller.errorMessage!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],

            const SizedBox(height: 20),
            PrimaryActionButton(
              label: _isSignUp ? 'Crear cuenta' : 'Iniciar sesión',
              icon: Icons.arrow_forward,
              isLoading: controller.isSubmitting,
              loadingLabel: _isSignUp ? 'Creando cuenta...' : 'Iniciando sesión...',
              onPressed: _handleSubmit,
            ),
            const SizedBox(height: 12),

            // Deshabilitado a propósito: el inicio de sesión con
            // Google requiere un flujo OAuth de escritorio (navegador
            // + servidor local) que todavía no está implementado.
            const OutlineActionButton(
              label: 'Continuar con Google (próximamente)',
              icon: Icons.g_mobiledata,
              onPressed: null,
            ),

            const SizedBox(height: 16),
            Center(
              child: TextButton(
                onPressed: controller.isSubmitting ? null : _toggleMode,
                child: Text(
                  _isSignUp
                      ? '¿Ya tienes cuenta? Inicia sesión'
                      : '¿No tienes cuenta? Regístrate',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBrand(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primary,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(Icons.auto_awesome, color: Colors.white, size: 21),
        ),
        const SizedBox(width: 12),
        Text(
          AppConstants.appName,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}
