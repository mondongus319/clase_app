import 'package:flutter/material.dart';
import '../../models/lesson_plan.dart';
import '../../services/ai_service.dart';
import '../../services/cloud_ai_service.dart';
import '../../services/docx_word_service.dart';
import '../../services/gemini_ai_service.dart';
import '../../services/word_service.dart';
import '../../utils/constants.dart';
import '../../utils/validators.dart';

/// Controlador de la pantalla "Nuevo Plan".
/// Gestiona el estado del formulario, las validaciones y la comunicación
/// con AIService y WordService. La UI (NewPlanScreen) solo debe leer este
/// estado y llamar sus métodos, nunca contener lógica propia.
class NewPlanController extends ChangeNotifier {
  NewPlanController({
    required Future<String> Function() getIdToken,
    AIService? aiService,
    WordService? wordService,
  })  : _aiService = aiService ?? _resolveDefaultAIService(getIdToken),
        _wordService = wordService ?? DocxWordService();

  /// Elige automáticamente qué AIService usar, sin necesidad de tocar
  /// código:
  /// 1. Si hay `GENERATE_PLAN_URL` (la Cloud Function `generatePlan`
  ///    ya desplegada), usa [CloudAIService] — la forma de producción:
  ///    la clave de Gemini vive solo en el servidor, nunca en el .exe.
  /// 2. Si no hay esa URL pero sí `GEMINI_API_KEY`, usa
  ///    [GeminiAIService] directamente — solo para pruebas locales
  ///    rápidas sin depender del backend (aquí la clave sí queda
  ///    embebida en la app, úsalo solo en tu propia máquina de
  ///    desarrollo).
  /// 3. Si no hay ninguna de las dos, usa MockAIService, igual que
  ///    siempre.
  static AIService _resolveDefaultAIService(
    Future<String> Function() getIdToken,
  ) {
    const String functionUrl = String.fromEnvironment('GENERATE_PLAN_URL');
    if (functionUrl.isNotEmpty) {
      return CloudAIService(functionUrl: functionUrl, getIdToken: getIdToken);
    }
    const String geminiApiKey = String.fromEnvironment('GEMINI_API_KEY');
    if (geminiApiKey.isEmpty) {
      return const MockAIService();
    }
    return GeminiAIService(apiKey: geminiApiKey);
  }

  final AIService _aiService;
  final WordService _wordService;

  final formKey = GlobalKey<FormState>();

  final subjectController = TextEditingController();
  final topicController = TextEditingController();

  /// Grupo/sección del curso (ej. "B", "401"), opcional — se combina
  /// con [grade] y [studentsCountController] para armar el texto de
  /// "información del curso" que reciben AIService y la plantilla de
  /// Word (ver [_courseInformation]).
  final groupController = TextEditingController();

  /// Número de estudiantes, opcional — validar con [validateStudentsCount].
  final studentsCountController = TextEditingController();

  /// Notas libres y opcionales del profesor para guiar la generación
  /// (ej. "el grupo tiene estudiantes con necesidades especiales").
  final additionalInstructionsController = TextEditingController();

  /// Texto de la duración personalizada, solo se usa cuando [duration]
  /// es [AppConstants.customDurationOption].
  final customDurationController = TextEditingController();

  String? duration;

  /// Grado/nivel del curso, opcional (ver [GradeDropdownField]).
  String? grade;

  final Set<String> selectedResources = {};

  bool isGenerating = false;
  bool hasGeneratedPlan = false;
  LessonPlan? generatedPlan;

  /// Mensaje de error de la última generación fallida, o null si la
  /// última generación fue exitosa (o aún no se ha intentado ninguna).
  String? errorMessage;

  /// Mensaje de error de la última exportación a Word fallida, o null
  /// si la última exportación fue exitosa/cancelada (o aún no se ha
  /// intentado ninguna).
  String? wordExportError;

  String? validateSubject(String? value) =>
      Validators.requiredField(value, 'la materia');

  String? validateTopic(String? value) =>
      Validators.requiredField(value, 'el tema de la clase');

  String? validateDuration(String? value) => Validators.requiredSelection(
        value,
        'Por favor, selecciona la duración de la clase.',
      );

  String? validateStudentsCount(String? value) =>
      Validators.optionalPositiveInteger(value, 'estudiantes');

  void setDuration(String? value) {
    duration = value;
    if (value != AppConstants.customDurationOption) {
      // Si el profesor vuelve a una opción fija, se descarta el texto
      // personalizado que hubiera escrito antes.
      customDurationController.clear();
    }
    notifyListeners();
  }

  void setGrade(String? value) {
    grade = value;
    notifyListeners();
  }

  void toggleResource(String resource) {
    if (selectedResources.contains(resource)) {
      selectedResources.remove(resource);
    } else {
      selectedResources.add(resource);
    }
    notifyListeners();
  }

  /// Plan que debe mostrarse en la vista previa: el generado, o uno de
  /// ejemplo mientras el usuario no ha generado ninguno todavía.
  LessonPlan get previewPlan => generatedPlan ?? LessonPlan.sample();

  /// Duración final a enviar a la IA: si se eligió "Otra duración..."
  /// en el dropdown, usa el texto personalizado; si no, la opción fija
  /// seleccionada.
  String get _resolvedDuration {
    if (duration == AppConstants.customDurationOption) {
      return customDurationController.text.trim();
    }
    return duration ?? '';
  }

  /// Arma el texto de "información del curso" a partir de grado, grupo
  /// y número de estudiantes (campos separados en el formulario), para
  /// mantener el mismo formato de texto libre que ya esperan
  /// [AIService] y la plantilla de Word.
  String get _courseInformation {
    final List<String> parts = [];
    if (grade != null && grade!.isNotEmpty) {
      final String group = groupController.text.trim();
      parts.add(group.isEmpty ? 'Grado $grade' : 'Grado $grade $group');
    }
    final String students = studentsCountController.text.trim();
    if (students.isNotEmpty) {
      parts.add('$students estudiantes');
    }
    return parts.join(', ');
  }

  /// Genera un plan de clase a partir de los datos del formulario usando
  /// [AIService] (MockAIService o GeminiAIService, según haya o no una
  /// API key configurada — ver [_resolveDefaultAIService]).
  Future<void> generatePlan() async {
    if (!(formKey.currentState?.validate() ?? false)) {
      return;
    }

    isGenerating = true;
    errorMessage = null;
    notifyListeners();

    try {
      generatedPlan = await _aiService.generatePlan(
        subject: subjectController.text.trim(),
        topic: topicController.text.trim(),
        duration: _resolvedDuration,
        resources: selectedResources.toList(),
        courseInformation: _courseInformation,
        additionalInstructions: additionalInstructionsController.text.trim(),
      );
      hasGeneratedPlan = true;
    } catch (_) {
      // Se captura cualquier falla del servicio (por ejemplo, de red o
      // del proveedor de IA) para nunca dejar la pantalla atascada en
      // "Generando...".
      errorMessage = 'No se pudo generar el plan. Inténtalo de nuevo.';
    } finally {
      isGenerating = false;
      notifyListeners();
    }
  }

  /// Exporta el plan actualmente generado a Word usando [WordService].
  ///
  /// Devuelve `true` si el archivo se guardó, `false` si el usuario
  /// canceló el diálogo de guardado o si todavía no hay plan generado.
  /// En caso de error, [wordExportError] queda con un mensaje para
  /// mostrarle al usuario.
  Future<bool> downloadWord() async {
    final plan = generatedPlan;
    if (plan == null) return false;

    wordExportError = null;
    notifyListeners();

    try {
      final bool saved = await _wordService.exportToDocx(plan);
      return saved;
    } catch (_) {
      wordExportError = 'No se pudo generar el documento Word. Inténtalo de nuevo.';
      return false;
    } finally {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    subjectController.dispose();
    topicController.dispose();
    groupController.dispose();
    studentsCountController.dispose();
    additionalInstructionsController.dispose();
    customDurationController.dispose();
    super.dispose();
  }
}
