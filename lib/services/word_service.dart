import '../models/lesson_plan.dart';

/// Contrato para la exportación de un [LessonPlan] a un documento Word.
abstract class WordService {
  /// Exporta [plan] a un documento Word, dejando que el usuario elija
  /// dónde guardarlo.
  ///
  /// Devuelve `true` si el archivo se guardó, `false` si el usuario
  /// canceló el diálogo de guardado (no es un error). Ante cualquier
  /// otro problema (plantilla inválida, error de escritura, etc.) debe
  /// lanzar [WordServiceException].
  Future<bool> exportToDocx(LessonPlan plan);
}

/// Implementación simulada de [WordService], usada antes de la Etapa 8
/// y todavía disponible para pruebas rápidas sin tocar el sistema de
/// archivos real.
class MockWordService implements WordService {
  const MockWordService();

  static const Duration _simulatedDelay = Duration(milliseconds: 600);

  @override
  Future<bool> exportToDocx(LessonPlan plan) async {
    await Future.delayed(_simulatedDelay);
    return true;
  }
}

/// Error al exportar un [LessonPlan] a Word (plantilla inválida,
/// fallo al escribir el archivo, etc.).
class WordServiceException implements Exception {
  const WordServiceException(this.message);

  final String message;

  @override
  String toString() => message;
}
