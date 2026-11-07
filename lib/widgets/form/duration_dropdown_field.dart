import 'package:flutter/material.dart';
import '../../utils/constants.dart';

/// Selector desplegable para la duración de la clase.
///
/// Además de las opciones sugeridas, incluye "Otra duración..." al
/// final de la lista: al elegirla aparece un campo de texto para que
/// el profesor escriba una duración personalizada (ej. "50 minutos")
/// cuando ninguna de las opciones fijas encaja con su horario.
class DurationDropdownField extends StatelessWidget {
  final String? value;
  final ValueChanged<String?> onChanged;
  final TextEditingController customController;

  const DurationDropdownField({
    super.key,
    required this.value,
    required this.onChanged,
    required this.customController,
  });

  bool get _isCustomSelected => value == AppConstants.customDurationOption;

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
          items: [
            ...AppConstants.durationOptions,
            AppConstants.customDurationOption,
          ].map((d) => DropdownMenuItem(value: d, child: Text(d))).toList(),
          onChanged: onChanged,
          validator: (v) => v == null || v.isEmpty ? 'Selecciona una duración' : null,
        ),
        if (_isCustomSelected) ...[
          const SizedBox(height: 12),
          TextFormField(
            controller: customController,
            decoration: const InputDecoration(
              hintText: 'Ej: 50 minutos',
              prefixIcon: Icon(Icons.edit_outlined, size: 20),
            ),
            // Solo es obligatorio cuando "Otra duración..." está
            // seleccionada; si el profesor vuelve a una opción fija,
            // este campo deja de validarse (y NewPlanController lo
            // ignora al armar la duración final).
            validator: (v) {
              if (!_isCustomSelected) return null;
              return v == null || v.trim().isEmpty
                  ? 'Escribe la duración personalizada.'
                  : null;
            },
          ),
        ],
      ],
    );
  }
}
