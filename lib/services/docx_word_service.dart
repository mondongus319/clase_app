import 'dart:io';
import 'dart:typed_data';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/services.dart' show rootBundle;

import '../models/lesson_plan.dart';
import 'docx_template_engine.dart';
import 'template_storage_service.dart';
import 'word_service.dart';

/// Implementación real de [WordService].
///
/// Rellena una plantilla `.docx` (la de la institución del profesor si
/// subió una en la pantalla "Plantillas", o si no la plantilla propia
/// de PlanIA empaquetada como asset) con los datos del [LessonPlan], y
/// deja que el usuario elija dónde guardar el resultado con el
/// diálogo nativo de "Guardar como".
class DocxWordService implements WordService {
  DocxWordService({
    TemplateStorageService templateStorage =
        const LocalTemplateStorageService(),
  }) : _templateStorage = templateStorage;

  static const String _defaultTemplateAsset =
      'assets/templates/default_template.docx';

  final TemplateStorageService _templateStorage;

  /// Bytes de la plantilla por defecto de PlanIA. Se expone como
  /// método estático para que también la use la pantalla "Plantillas"
  /// (botón "Descargar plantilla de ejemplo") sin duplicar la carga
  /// del asset.
  static Future<Uint8List> loadDefaultTemplateBytes() async {
    final ByteData data = await rootBundle.load(_defaultTemplateAsset);
    return data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
  }

  @override
  Future<bool> exportToDocx(LessonPlan plan) async {
    final Uint8List templateBytes = await _loadTemplateBytes();

    final Uint8List filledBytes;
    try {
      filledBytes = DocxTemplateEngine.fill(
        templateBytes: templateBytes,
        variables: _buildVariables(plan),
        lists: _buildLists(plan),
      );
    } on DocxTemplateException catch (e) {
      throw WordServiceException(e.message);
    }

    final FileSaveLocation? location = await getSaveLocation(
      suggestedName: _suggestedFileName(plan),
      acceptedTypeGroups: const [
        XTypeGroup(label: 'Documento Word', extensions: ['docx']),
      ],
    );

    if (location == null) {
      // El usuario cerró o canceló el diálogo de guardado: no es un
      // error, simplemente no se generó el archivo.
      return false;
    }

    try {
      final File file = File(location.path);
      await file.writeAsBytes(filledBytes, flush: true);
    } on FileSystemException catch (e) {
      throw WordServiceException(
        'No se pudo guardar el archivo en "${location.path}": ${e.message}',
      );
    }

    return true;
  }

  Future<Uint8List> _loadTemplateBytes() async {
    final Uint8List? custom = await _templateStorage.loadCustomTemplate();
    if (custom != null) return custom;
    return loadDefaultTemplateBytes();
  }

  String _suggestedFileName(LessonPlan plan) {
    final String base =
        plan.topic.trim().isEmpty ? 'plan_de_clase' : plan.topic.trim();
    final String sanitized = base
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9áéíóúñ\s-]', caseSensitive: false), '')
        .trim()
        .replaceAll(RegExp(r'\s+'), '_');
    final String safeName = sanitized.isEmpty ? 'plan_de_clase' : sanitized;
    return '$safeName.docx';
  }

  Map<String, String> _buildVariables(LessonPlan plan) {
    return {
      'titulo': plan.title,
      'materia': plan.subject,
      'tema': plan.topic,
      'duracion': plan.duration,
      'recursos':
          plan.resources.isEmpty ? 'No especificados' : plan.resources.join(', '),
      'informacion_curso': plan.courseInformation.isEmpty
          ? 'No especificada'
          : plan.courseInformation,
    };
  }

  Map<String, List<String>> _buildLists(LessonPlan plan) {
    return {
      'objetivos': plan.objectives,
      'actividades_inicio': plan.introductionActivities,
      'actividades_desarrollo': plan.developmentActivities,
      'actividades_cierre': plan.closingActivities,
      'evaluacion': plan.evaluation,
    };
  }
}
