import 'package:flutter/material.dart';
import '../../utils/constants.dart';

/// Selector desplegable para la duración de la clase.
class DurationDropdownField extends StatelessWidget {
  final String? value;
  final ValueChanged<String?> onChanged;

  const DurationDropdownField({
    super.key,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Duración de la clase', style: TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          initialValue: value,
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.schedule_outlined, size: 20),
          ),
          hint: const Text('Selecciona la duración'),
          items: AppConstants.durationOptions
              .map((d) => DropdownMenuItem(value: d, child: Text(d)))
              .toList(),
          onChanged: onChanged,
          validator: (v) => v == null || v.isEmpty ? 'Selecciona una duración' : null,
        ),
      ],
    );
  }
}