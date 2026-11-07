import 'package:flutter/material.dart';
import '../../utils/constants.dart';

/// Selector desplegable opcional para el grado/nivel del curso.
///
/// Reemplaza la parte de "grado" que antes vivía mezclada dentro de un
/// único campo de texto libre ("Información del curso / grado"), para
/// que NewPlanController pueda enviarle a la IA un dato más preciso.
class GradeDropdownField extends StatelessWidget {
  final String? value;
  final ValueChanged<String?> onChanged;

  const GradeDropdownField({
    super.key,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Grado / nivel (opcional)', style: TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          initialValue: value,
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.school_outlined, size: 20),
          ),
          hint: const Text('Selecciona el grado'),
          items: AppConstants.gradeOptions
              .map((g) => DropdownMenuItem(value: g, child: Text(g)))
              .toList(),
          onChanged: onChanged,
        ),
      ],
    );
  }
}
