import 'package:flutter/material.dart';
import '../../utils/constants.dart';

/// Selector múltiple de recursos disponibles, distribuido en grid
/// para aprovechar el ancho del panel de formulario.
class ResourcesSelector extends StatelessWidget {
  final Set<String> selected;
  final ValueChanged<String> onToggle;

  const ResourcesSelector({
    super.key,
    required this.selected,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Recursos disponibles', style: TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: AppConstants.availableResources.map((resource) {
            final bool isSelected = selected.contains(resource);
            return _ResourceChip(
              label: resource,
              selected: isSelected,
              onTap: () => onToggle(resource),
            );
          }).toList(),
        ),
      ],
    );
  }
}

class _ResourceChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _ResourceChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  static const Map<String, IconData> _icons = {
    'Tablero': Icons.dashboard_outlined,
    'Proyector': Icons.videocam_outlined,
    'Computadores': Icons.computer_outlined,
    'Laboratorio': Icons.science_outlined,
    'Libros de texto': Icons.menu_book_outlined,
    'Internet': Icons.wifi_outlined,
    'Material didáctico': Icons.extension_outlined,
    'Otros': Icons.more_horiz_outlined,
  };

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        constraints: const BoxConstraints(minWidth: 150),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: selected ? colorScheme.primaryContainer : Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected ? colorScheme.primary : Theme.of(context).dividerColor,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              selected ? Icons.check_box : Icons.check_box_outline_blank,
              size: 18,
              color: selected ? colorScheme.primary : colorScheme.outline,
            ),
            const SizedBox(width: 8),
            Icon(_icons[label] ?? Icons.check_circle_outline, size: 18),
            const SizedBox(width: 6),
            Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
          ],
        ),
      ),
    );
  }
}