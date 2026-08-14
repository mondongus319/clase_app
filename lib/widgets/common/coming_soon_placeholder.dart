import 'package:flutter/material.dart';

/// Placeholder reutilizable para secciones aún sin funcionalidad
/// (Historial, Plantillas, Configuración, Suscripción).
class ComingSoonPlaceholder extends StatelessWidget {
  final String title;
  final String message;
  final IconData icon;

  const ComingSoonPlaceholder({
    super.key,
    required this.title,
    this.message = 'Esta sección estará disponible próximamente.',
    this.icon = Icons.construction_outlined,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56, color: colorScheme.outline),
            const SizedBox(height: 20),
            Text(title, style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ],
        ),
      ),
    );
  }
}