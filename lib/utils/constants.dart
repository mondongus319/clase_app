/// Constantes generales de la aplicación PlanIA.
class AppConstants {
  static const String appName = 'PlanIA';
  static const String appTagline = 'Tu asistente docente con IA';

  /// Duraciones sugeridas para el dropdown de "Duración de la clase".
  static const List<String> durationOptions = [
    '30 minutos',
    '45 minutos',
    '60 minutos',
    '90 minutos',
    '120 minutos',
  ];

  /// Valor especial en el dropdown de duración que activa un campo de
  /// texto para que el profesor escriba una duración personalizada
  /// (ej. "50 minutos") cuando ninguna opción sugerida encaja.
  static const String customDurationOption = 'Otra duración...';

  /// Grados/niveles sugeridos para el campo opcional "Grado / nivel"
  /// del formulario de "Nuevo plan".
  static const List<String> gradeOptions = [
    'Preescolar',
    'Transición',
    '1°',
    '2°',
    '3°',
    '4°',
    '5°',
    '6°',
    '7°',
    '8°',
    '9°',
    '10°',
    '11°',
    'Educación superior',
    'Otro',
  ];

  /// Recursos disponibles seleccionables en el formulario.
  static const List<String> availableResources = [
    'Tablero',
    'Proyector',
    'Computadores',
    'Laboratorio',
    'Libros de texto',
    'Internet',
    'Material didáctico',
    'Otros',
  ];

  /// Sugerencias de materias (el campo sigue siendo de texto libre).
  static const List<String> suggestedSubjects = [
    'Matemáticas',
    'Ciencias',
    'Español',
    'Historia',
    'Física',
    'Química',
    'Inglés',
    'Tecnología',
    'Educación física',
  ];
}

/// Índices del menú lateral. Se usan para controlar la navegación
/// en AppShell sin depender de números mágicos dispersos en el código.
enum SidebarSection {
  newPlan,
  history,
  templates,
  settings,
  subscription,
}