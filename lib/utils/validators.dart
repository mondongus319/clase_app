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

  /// Valida un campo numérico opcional (ej. número de estudiantes):
  /// vacío está bien (el campo es opcional), pero si el profesor
  /// escribió algo, debe ser un número entero positivo.
  static String? optionalPositiveInteger(String? value, String fieldLabel) {
    if (value == null || value.trim().isEmpty) {
      return null;
    }
    final int? parsed = int.tryParse(value.trim());
    if (parsed == null || parsed <= 0) {
      return 'Ingresa un número válido de $fieldLabel.';
    }
    return null;
  }

  /// Valida un correo obligatorio con una comprobación mínima de
  /// formato (no reemplaza la validación real que hace Firebase).
  static String? requiredEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Por favor, ingresa tu correo.';
    }
    if (!value.contains('@') || !value.contains('.')) {
      return 'Ingresa un correo válido.';
    }
    return null;
  }

  /// Valida que un campo tenga al menos [length] caracteres (ej. la
  /// contraseña). [fieldLabel] debe incluir el artículo, ej. "la
  /// contraseña", para que el mensaje quede bien formado.
  static String? minLength(String? value, int length, String fieldLabel) {
    if (value == null || value.length < length) {
      return 'Debes ingresar $fieldLabel de al menos $length caracteres.';
    }
    return null;
  }
}