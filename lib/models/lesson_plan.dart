/// Modelo de datos que representa un plan de clase completo.
///
/// Es el resultado de la generación (real o simulada) por parte de
/// `AIService` y la fuente de datos tanto para la vista previa
/// (`PreviewPanel`) como para la futura exportación a Word (`WordService`).
class LessonPlan {
  final String subject;
  final String topic;
  final String duration;
  final List<String> resources;
  final String courseInformation;
  final List<String> objectives;
  final List<String> introductionActivities;
  final List<String> developmentActivities;
  final List<String> closingActivities;
  final List<String> evaluation;

  const LessonPlan({
    required this.subject,
    required this.topic,
    required this.duration,
    required this.resources,
    required this.courseInformation,
    required this.objectives,
    required this.introductionActivities,
    required this.developmentActivities,
    required this.closingActivities,
    required this.evaluation,
  });

  /// Título legible para mostrar en la vista previa y, más adelante,
  /// como encabezado del documento Word exportado.
  String get title => 'Plan de Clase: $topic';

  /// Plan de ejemplo usado como vista previa antes de que el usuario
  /// genere uno real. Reemplaza los datos que antes estaban
  /// hardcodeados directamente en `PreviewPanel`.
  factory LessonPlan.sample() {
    return const LessonPlan(
      subject: 'Ejemplo',
      topic: 'Ejemplo',
      duration: '45 minutos',
      resources: [],
      courseInformation: '',
      objectives: [
        'Comprender el concepto principal del tema seleccionado.',
        'Aplicar lo aprendido en una actividad práctica.',
      ],
      introductionActivities: [
        'Activación de conocimientos previos con una pregunta guía.',
      ],
      developmentActivities: [
        'Explicación del tema con ejemplos y trabajo guiado en grupos.',
      ],
      closingActivities: [
        'Puesta en común de resultados y reflexión final.',
      ],
      evaluation: [
        'Lista de cotejo y autoevaluación breve.',
      ],
    );
  }
}
