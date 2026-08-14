import 'package:flutter/material.dart';
import 'preview_section.dart';
import '../buttons/outline_action_button.dart';

/// Panel derecho: vista previa del plan de clase generado (o de ejemplo).
class PreviewPanel extends StatelessWidget {
  final String planTitle;
  final VoidCallback onDownloadWord;

  const PreviewPanel({
    super.key,
    required this.planTitle,
    required this.onDownloadWord,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Icon(Icons.remove_red_eye_outlined, color: Theme.of(context).colorScheme.primary),
                const SizedBox(width: 8),
                Text('Vista previa del plan de clase', style: Theme.of(context).textTheme.titleMedium),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.description, color: Color(0xFF2B579A), size: 28),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          planTitle,
                          style: Theme.of(context).textTheme.titleLarge,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 28),
                  const PreviewSection(
                    title: 'Objetivos de aprendizaje',
                    icon: Icons.track_changes_outlined,
                    color: Color(0xFF2563EB),
                    items: [
                      'Comprender el concepto principal del tema seleccionado.',
                      'Aplicar lo aprendido en una actividad práctica.',
                    ],
                  ),
                  const PreviewSection(
                    title: 'Actividades de inicio',
                    icon: Icons.play_circle_outline,
                    color: Color(0xFF14B8A6),
                    items: ['Activación de conocimientos previos con una pregunta guía.'],
                  ),
                  const PreviewSection(
                    title: 'Actividades de desarrollo',
                    icon: Icons.menu_book_outlined,
                    color: Color(0xFF14B8A6),
                    items: ['Explicación del tema con ejemplos y trabajo guiado en grupos.'],
                  ),
                  const PreviewSection(
                    title: 'Actividades de cierre',
                    icon: Icons.check_circle_outline,
                    color: Color(0xFFD97706),
                    items: ['Puesta en común de resultados y reflexión final.'],
                  ),
                  const PreviewSection(
                    title: 'Evaluación',
                    icon: Icons.assignment_outlined,
                    color: Color(0xFFD93025),
                    items: ['Lista de cotejo y autoevaluación breve.'],
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: OutlineActionButton(
              label: 'Descargar Word',
              icon: Icons.file_download_outlined,
              onPressed: onDownloadWord,
            ),
          ),
        ],
      ),
    );
  }
}