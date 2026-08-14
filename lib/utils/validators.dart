/// Validaciones reutilizables con mensajes amigables para el usuario.
/// Ningún método aquí debe lanzar excepciones técnicas.
class Validators {
  static String? requiredField(String? value, String fieldLabel) {
    if (value == null || value.trim().isEmpty) {
      return 'Por favor, ingresa $fieldLabel.';
    }
    return null;
  }

  static String? requiredSelection(String? value, String message) {
    if (value == null || value.isEmpty) {
      return message;
    }
    return null;
  }
}