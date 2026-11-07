import 'dart:io';
import 'dart:typed_data';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';

import '../../services/docx_word_service.dart';
import '../../services/template_storage_service.dart';

/// Controlador de la pantalla "Plantillas".
/// Gestiona la plantilla Word de la institución del profesor: subirla,
/// quitarla (volver a la de PlanIA), y descargar la plantilla de
/// ejemplo de PlanIA como punto de partida para crear la propia.
class TemplatesController extends ChangeNotifier {
  TemplatesController({
    TemplateStorageService templateStorage =
        const LocalTemplateStorageService(),
  }) : _templateStorage = templateStorage {
    _loadStatus();
  }

  final TemplateStorageService _templateStorage;

  bool isLoading = true;
  bool hasCustomTemplate = false;
  bool isBusy = false;
  String? errorMessage;

  Future<void> _loadStatus() async {
    hasCustomTemplate = await _templateStorage.hasCustomTemplate();
    isLoading = false;
    notifyListeners();
  }

  /// Guarda [bytes] (el contenido de un .docx elegido por el usuario)
  /// como la plantilla de su institución.
  Future<void> setCustomTemplate(Uint8List bytes) async {
    isBusy = true;
    errorMessage = null;
    notifyListeners();

    try {
      await _templateStorage.saveCustomTemplate(bytes);
      hasCustomTemplate = true;
    } catch (_) {
      errorMessage = 'No se pudo guardar la plantilla. Inténtalo de nuevo.';
    } finally {
      isBusy = false;
      notifyListeners();
    }
  }

  /// Quita la plantilla de la institución: PlanIA vuelve a usar su
  /// plantilla por defecto.
  Future<void> removeCustomTemplate() async {
    isBusy = true;
    errorMessage = null;
    notifyListeners();

    try {
      await _templateStorage.clearCustomTemplate();
      hasCustomTemplate = false;
    } catch (_) {
      errorMessage = 'No se pudo quitar la plantilla. Inténtalo de nuevo.';
    } finally {
      isBusy = false;
      notifyListeners();
    }
  }

  /// Guarda en disco (donde el usuario elija) una copia de la
  /// plantilla de ejemplo de PlanIA, para que el profesor pueda
  /// abrirla en Word, agregarle el diseño de su institución sin borrar
  /// las etiquetas `{{...}}`, y luego subirla con [setCustomTemplate].
  ///
  /// Devuelve `true` si se guardó, `false` si el usuario canceló el
  /// diálogo de guardado.
  Future<bool> downloadSampleTemplate() async {
    isBusy = true;
    errorMessage = null;
    notifyListeners();

    try {
      final Uint8List bytes = await DocxWordService.loadDefaultTemplateBytes();

      final FileSaveLocation? location = await getSaveLocation(
        suggestedName: 'plantilla_planIA.docx',
        acceptedTypeGroups: const [
          XTypeGroup(label: 'Documento Word', extensions: ['docx']),
        ],
      );
      if (location == null) return false;

      await File(location.path).writeAsBytes(bytes, flush: true);
      return true;
    } catch (_) {
      errorMessage = 'No se pudo guardar la plantilla de ejemplo.';
      return false;
    } finally {
      isBusy = false;
      notifyListeners();
    }
  }
}
