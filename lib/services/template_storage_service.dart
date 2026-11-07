import 'dart:io';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';

/// Guarda y recupera la plantilla Word personalizada de la institución
/// del profesor (si la subió alguna vez). Sin una plantilla propia
/// guardada, PlanIA debe usar su plantilla por defecto.
abstract class TemplateStorageService {
  Future<bool> hasCustomTemplate();
  Future<Uint8List?> loadCustomTemplate();
  Future<void> saveCustomTemplate(Uint8List bytes);
  Future<void> clearCustomTemplate();
}

/// Implementación que guarda la plantilla como un archivo en la
/// carpeta de datos de la aplicación (local a este equipo: no se
/// sincroniza ni se sube a ningún servidor).
class LocalTemplateStorageService implements TemplateStorageService {
  const LocalTemplateStorageService();

  static const String _fileName = 'institution_template.docx';

  Future<File> _templateFile() async {
    final Directory dir = await getApplicationSupportDirectory();
    return File('${dir.path}${Platform.pathSeparator}$_fileName');
  }

  @override
  Future<bool> hasCustomTemplate() async {
    final File file = await _templateFile();
    return file.exists();
  }

  @override
  Future<Uint8List?> loadCustomTemplate() async {
    final File file = await _templateFile();
    if (!await file.exists()) return null;
    return file.readAsBytes();
  }

  @override
  Future<void> saveCustomTemplate(Uint8List bytes) async {
    final File file = await _templateFile();
    await file.writeAsBytes(bytes, flush: true);
  }

  @override
  Future<void> clearCustomTemplate() async {
    final File file = await _templateFile();
    if (await file.exists()) {
      await file.delete();
    }
  }
}
