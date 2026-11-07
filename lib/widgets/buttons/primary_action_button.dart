import 'package:flutter/material.dart';

/// Botón principal destacado, usado para "Generar con IA" y también
/// para acciones de autenticación ("Iniciar sesión", "Crear cuenta").
class PrimaryActionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback? onPressed;
  final bool isLoading;

  /// Texto que se muestra mientras [isLoading] es true. Cada pantalla
  /// pasa el suyo (ej. "Generando...", "Iniciando sesión...") en vez
  /// de tener un texto fijo que no tendría sentido fuera de un solo
  /// contexto.
  final String loadingLabel;

  const PrimaryActionButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
    this.isLoading = false,
    this.loadingLabel = 'Cargando...',
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton.icon(
        onPressed: isLoading ? null : onPressed,
        icon: isLoading
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
              )
            : Icon(icon),
        label: Text(isLoading ? loadingLabel : label),
      ),
    );
  }
}