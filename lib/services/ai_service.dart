import '../models/lesson_plan.dart';

/// Contrato para la generación de planes de clase con IA.
///
/// Etapa 6: solo se define el contrato y una implementación simulada
/// (`MockAIService`). La Etapa 7 conectará un proveedor real
/// (OpenAI/Gemini/Claude) creando otra implementación de esta misma
/// interfaz, sin que `NewPlanController` ni la UI deban cambiar.
abstract class AIService {
  Future<LessonPlan> generatePlan({
    required String subject,
    required String topic,
    required String duration,
    required List<String> resources,
    required String courseInformation,
    /// Notas libres y opcionales del profesor para guiar la
    /// generación (ej. "el grupo tiene estudiantes con necesidades
    /// especiales", "enfócate en trabajo colaborativo"). Cadena vacía
    /// si el profesor no escribió nada.
    required String additionalInstructions,
  });
}

/// Implementación simulada de [AIService].
///
/// No se conecta a ningún proveedor real todavía: simula el tiempo de
/// espera de una llamada a IA y devuelve un [LessonPlan] de ejemplo
/// construido a partir de los datos que el usuario ingresó en el
/// formulario.
class MockAIService implements AIService {
  const MockAIService();

  static const Duration _simulatedDelay = Duration(seconds: 1);

  @override
  Future<LessonPlan> generatePlan({
    required String subject,
    required String topic,
    required String duration,
    required List<String> resources,
    required String courseInformation,
    required String additionalInstructions,
  }) async {
    await Future.delayed(_simulatedDelay);

    return LessonPlan(
      subject: subject,
      topic: topic,
      duration: duration,
      resources: resources,
      courseInformation: courseInformation,
      objectives: [
        'Comprender los conceptos clave de "$topic" en $subject.',
        'Aplicar lo aprendido mediante una actividad práctica guiada.',
      ],
      introductionActivities: [
        'Activación de conocimientos previos sobre "$topic" con una pregunta guía.',
      ],
      developmentActivities: [
        'Explicación de "$topic" con ejemplos y trabajo guiado en grupos.',
        if (resources.isNotEmpty)
          'Uso de ${resources.join(', ')} como apoyo a la explicación.',
        if (additionalInstructions.trim().isNotEmpty)
          'Se tiene en cuenta la instrucción del profesor: '
              '"${additionalInstructions.trim()}".',
      ],
      closingActivities: [
        'Puesta en común de resultados y reflexión final sobre "$topic".',
      ],
      evaluation: [
        'Lista de cotejo y autoevaluación breve sobre los objetivos de la clase.',
      ],
    );
  }
}

/// Excepción para errores de generación en cualquier implementación de
/// [AIService] (fallas de red, respuesta inválida del proveedor,
/// límites de uso alcanzados, etc.).
///
/// Existe para que quien consuma el servicio (`NewPlanController`)
/// pueda capturar errores de IA de forma genérica, sin acoplarse a los
/// detalles internos de cada proveedor concreto.
class AIServiceException implements Exception {
  const AIServiceException(this.message);

  final String message;

  @override
  String toString() => message;
}
