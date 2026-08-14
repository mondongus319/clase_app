import 'package:flutter/material.dart';

/// Botón secundario tipo outline, usado para "Descargar Word".
class OutlineActionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback? onPressed;

  const OutlineActionButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return SizedBox(
      width: double.infinity,
      height: 52,
      child: OutlinedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, color: colorScheme.primary),
        label: Text(label, style: TextStyle(color: colorScheme.primary)),
      ),
    );
  }
}