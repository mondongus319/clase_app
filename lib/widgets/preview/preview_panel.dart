import 'package:flutter/material.dart';
import 'preview_section.dart';
import '../buttons/outline_action_button.dart';
import '../../models/lesson_plan.dart';

/// Panel derecho: vista previa del plan de clase generado (o de ejemplo).
class PreviewPanel extends StatelessWidget {
  final LessonPlan plan;
  final VoidCallback onDownloadWord;

  const PreviewPanel({
    super.key,
    required this.plan,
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
                          plan.title,
                          style: Theme.of(context).textTheme.titleLarge,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 28),
                  PreviewSection(
                    title: 'Objetivos de aprendizaje',
                    icon: Icons.track_changes_outlined,
                    color: const Color(0xFF2563EB),
                    items: plan.objectives,
                  ),
                  PreviewSection(
                    title: 'Actividades de inicio',
                    icon: Icons.play_circle_outline,
                    color: const Color(0xFF14B8A6),
                    items: plan.introductionActivities,
                  ),
                  PreviewSection(
                    title: 'Actividades de desarrollo',
                    icon: Icons.menu_book_outlined,
                    color: const Color(0xFF14B8A6),
                    items: plan.developmentActivities,
                  ),
                  PreviewSection(
                    title: 'Actividades de cierre',
                    icon: Icons.check_circle_outline,
                    color: const Color(0xFFD97706),
                    items: plan.closingActivities,
                  ),
                  PreviewSection(
                    title: 'Evaluación',
                    icon: Icons.assignment_outlined,
                    color: const Color(0xFFD93025),
                    items: plan.evaluation,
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
