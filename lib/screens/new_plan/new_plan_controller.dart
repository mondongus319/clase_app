import 'package:flutter/material.dart';
import '../../utils/validators.dart';

/// Controlador de la pantalla "Nuevo Plan".
/// Gestiona el estado del formulario, las validaciones y expone los
/// puntos de conexión hacia AIService (Etapa 7) y WordService (Etapa 8).
/// La UI (NewPlanScreen) solo debe leer este estado y llamar sus métodos,
/// nunca contener lógica propia.
class NewPlanController extends ChangeNotifier {
  final formKey = GlobalKey<FormState>();

  final subjectController = TextEditingController();
  final topicController = TextEditingController();
  final courseInfoController = TextEditingController();

  String? duration;
  final Set<String> selectedResources = {};

  bool isGenerating = false;
  bool hasGeneratedPlan = false;

  String? validateSubject(String? value) =>
      Validators.requiredField(value, 'la materia');

  String? validateTopic(String? value) =>
      Validators.requiredField(value, 'el tema de la clase');

  String? validateDuration(String? value) => Validators.requiredSelection(
        value,
        'Por favor, selecciona la duración de la clase.',
      );

  void setDuration(String? value) {
    duration = value;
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

  String get previewTitle {
    final topic = topicController.text.trim();
    return topic.isEmpty ? 'Plan de Clase: Ejemplo' : 'Plan de Clase: $topic';
  }

  /// Punto de conexión con la generación de IA.
  /// Por ahora simula el proceso; en la Etapa 7 este método invocará
  /// a AIService.generatePlan() con los datos del formulario.
  Future<void> generatePlan() async {
    if (!(formKey.currentState?.validate() ?? false)) {
      return;
    }

    isGenerating = true;
    notifyListeners();

    await Future.delayed(const Duration(seconds: 1));
    // TODO(Etapa 7): reemplazar por AIService real y mapear su
    // respuesta a un LessonPlan.

    hasGeneratedPlan = true;
    isGenerating = false;
    notifyListeners();
  }

  /// Punto de conexión con la exportación a Word.
  /// Por ahora no hace nada real; en la Etapa 8 invocará a WordService.
  Future<void> downloadWord() async {
    // TODO(Etapa 8): reemplazar por WordService.exportToDocx().
  }

  @override
  void dispose() {
    subjectController.dispose();
    topicController.dispose();
    courseInfoController.dispose();
    super.dispose();
  }
}