import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:xml/xml.dart';

/// Motor genérico de relleno de plantillas Word (.docx).
///
/// No sabe nada de `LessonPlan` ni de PlanIA: recibe los bytes de una
/// plantilla `.docx` cualquiera, un mapa de variables simples y un mapa
/// de listas, y devuelve los bytes de un `.docx` nuevo con esos datos
/// insertados. Así sirve tanto para la plantilla propia de PlanIA como
/// para la plantilla que suba una institución (Etapa 8).
///
/// ── Sintaxis de las plantillas ──────────────────────────────────────
/// - Variable simple: escribir `{{clave}}` en cualquier parte del texto
///   (ej. `{{materia}}`). Se reemplaza in-place por el valor de texto.
/// - Lista (para viñetas/actividades): un párrafo que contenga
///   `{{clave}}` de una lista se repite una vez por cada elemento de
///   esa lista, conservando el estilo del párrafo (ej. viñeta). No
///   mezcles una etiqueta de lista con otro texto importante en el
///   mismo párrafo aparte del propio `{{clave}}`.
///
/// ── Metadatos del documento ──────────────────────────────────────
/// Además del contenido, `fill` actualiza `docProps/core.xml` (si la
/// plantilla lo trae, como todas las .docx reales): pone la fecha de
/// creación/modificación en el momento exacto en que se genera el
/// documento, y deja en blanco autor/último editor/descripción. Esto
/// evita que cada plan descargado herede metadatos de la plantilla
/// original (por ejemplo, el nombre de la herramienta con la que se
/// construyó la plantilla, o una fecha de creación fija y antigua),
/// sin importar si la plantilla es la de PlanIA o una institucional.
///
/// ── Limitaciones conocidas de esta primera versión ─────────────────
/// - Procesa párrafos en el cuerpo del documento y dentro de celdas de
///   tabla (incluyendo tablas anidadas dentro de otras celdas), pero
///   no procesa texto dentro de encabezados ni pies de página.
/// - Un párrafo que contiene una etiqueta se reescribe como un único
///   "run": si esa etiqueta estaba mezclada con varios estilos de
///   texto distintos dentro del mismo párrafo (ej. parte en negrita,
///   parte no), se pierde esa mezcla y queda todo con el estilo del
///   primer run. El estilo del párrafo en sí (viñeta, encabezado,
///   etc.) sí se conserva.
class DocxTemplateEngine {
  const DocxTemplateEngine._();

  static const String _wordDocumentEntry = 'word/document.xml';
  static const String _corePropertiesEntry = 'docProps/core.xml';
  static final RegExp _tagPattern = RegExp(r'\{\{(\w+)\}\}');

  /// Rellena [templateBytes] (el contenido de un archivo .docx) con
  /// [variables] (reemplazos simples de texto) y [lists] (párrafos que
  /// se repiten una vez por elemento). Devuelve los bytes del .docx
  /// resultante.
  static Uint8List fill({
    required Uint8List templateBytes,
    required Map<String, String> variables,
    required Map<String, List<String>> lists,
  }) {
    final Archive archive = ZipDecoder().decodeBytes(templateBytes);

    ArchiveFile? documentEntry;
    for (final file in archive.files) {
      if (file.name == _wordDocumentEntry) {
        documentEntry = file;
        break;
      }
    }
    if (documentEntry == null) {
      throw const DocxTemplateException(
        'La plantilla no parece un archivo .docx válido '
        '(no se encontró word/document.xml).',
      );
    }

    final String xmlString = utf8.decode(documentEntry.content as List<int>);
    final XmlDocument document = XmlDocument.parse(xmlString);

    XmlElement? body;
    for (final element in document.rootElement.childElements) {
      if (element.name.local == 'body') {
        body = element;
        break;
      }
    }
    if (body == null) {
      throw const DocxTemplateException(
        'La plantilla no tiene un cuerpo de documento reconocible.',
      );
    }

    _processContainer(body, variables, lists);

    final Uint8List newXmlBytes = Uint8List.fromList(
      utf8.encode(document.toXmlString()),
    );
    final Uint8List? newCoreBytes = _buildUpdatedCoreProperties(archive);

    final Archive newArchive = Archive();
    for (final file in archive.files) {
      if (file.name == _wordDocumentEntry) {
        newArchive.addFile(
          ArchiveFile(file.name, newXmlBytes.length, newXmlBytes),
        );
      } else if (file.name == _corePropertiesEntry && newCoreBytes != null) {
        newArchive.addFile(
          ArchiveFile(file.name, newCoreBytes.length, newCoreBytes),
        );
      } else {
        newArchive.addFile(
          ArchiveFile(file.name, file.content.length, file.content),
        );
      }
    }

    final List<int>? encoded = ZipEncoder().encode(newArchive);
    if (encoded == null) {
      throw const DocxTemplateException(
        'No se pudo generar el archivo .docx final.',
      );
    }
    return Uint8List.fromList(encoded);
  }

  /// Reescribe los hijos directos de [container] (el `<w:body>` del
  /// documento, o una celda `<w:tc>` de una tabla): expande párrafos
  /// con etiquetas de lista, sustituye variables simples en párrafos
  /// normales, y desciende dentro de cualquier `<w:tbl>` para procesar
  /// también los párrafos de sus celdas (incluidas tablas anidadas
  /// dentro de otras celdas). Así una plantilla institucional puede
  /// usar tablas para su encabezado, no solo párrafos sueltos.
  static void _processContainer(
    XmlElement container,
    Map<String, String> variables,
    Map<String, List<String>> lists,
  ) {
    final List<XmlNode> newChildren = [];
    for (final XmlNode child in container.children.toList()) {
      if (child is XmlElement && child.name.local == 'p') {
        newChildren.addAll(_processParagraph(child, variables, lists));
      } else if (child is XmlElement && child.name.local == 'tbl') {
        for (final row in child.childElements) {
          if (row.name.local != 'tr') continue;
          for (final cell in row.childElements) {
            if (cell.name.local != 'tc') continue;
            _processContainer(cell, variables, lists);
          }
        }
        newChildren.add(child);
      } else {
        newChildren.add(child);
      }
    }

    container.children
      ..clear()
      ..addAll(newChildren);
  }

  /// Si la plantilla trae `docProps/core.xml` (metadatos del documento:
  /// autor, fechas, descripción), devuelve una versión actualizada con
  /// la fecha de creación/modificación puesta en el momento actual, y
  /// autor/último editor/descripción en blanco. Devuelve `null` si la
  /// plantilla no trae ese archivo (no debería pasar en un .docx real,
  /// pero se maneja con cuidado igual).
  static Uint8List? _buildUpdatedCoreProperties(Archive archive) {
    ArchiveFile? coreEntry;
    for (final file in archive.files) {
      if (file.name == _corePropertiesEntry) {
        coreEntry = file;
        break;
      }
    }
    if (coreEntry == null) return null;

    final String xmlString = utf8.decode(coreEntry.content as List<int>);
    final XmlDocument coreDocument = XmlDocument.parse(xmlString);
    final XmlElement root = coreDocument.rootElement;

    final String now = _nowAsW3cdtf();
    final List<XmlNode> newChildren = [];
    for (final XmlNode child in root.children.toList()) {
      if (child is! XmlElement) {
        newChildren.add(child);
        continue;
      }
      switch (child.name.local) {
        case 'creator':
        case 'lastModifiedBy':
        case 'description':
          newChildren.add(_textElement(child, ''));
          break;
        case 'created':
        case 'modified':
          newChildren.add(_textElement(child, now));
          break;
        default:
          newChildren.add(child);
      }
    }

    root.children
      ..clear()
      ..addAll(newChildren);

    return Uint8List.fromList(utf8.encode(coreDocument.toXmlString()));
  }

  /// Fecha/hora actual en formato W3CDTF (`2026-09-02T20:49:47Z`), el
  /// que usa Word en `docProps/core.xml` para fechas de creación y
  /// modificación.
  static String _nowAsW3cdtf() {
    final DateTime now = DateTime.now().toUtc();
    String two(int n) => n.toString().padLeft(2, '0');
    return '${now.year}-${two(now.month)}-${two(now.day)}'
        'T${two(now.hour)}:${two(now.minute)}:${two(now.second)}Z';
  }

  /// Reconstruye un elemento XML con el mismo nombre y los mismos
  /// atributos que [template] (por ejemplo, para conservar
  /// `xsi:type="dcterms:W3CDTF"` en las fechas), pero con [innerText]
  /// como único contenido de texto. Igual que `_buildParagraph`, se
  /// arma como texto y se reparsea en vez de usar los constructores de
  /// `XmlElement` directamente.
  static XmlElement _textElement(XmlElement template, String innerText) {
    final String tagName = template.name.qualified;
    final StringBuffer attrs = StringBuffer();
    for (final attribute in template.attributes) {
      attrs.write(
        ' ${attribute.name.qualified}="${_escapeXmlAttr(attribute.value)}"',
      );
    }
    final String escaped = _escapeXmlText(innerText);
    final XmlDocument doc = XmlDocument.parse(
      '<$tagName$attrs>$escaped</$tagName>',
    );
    return doc.rootElement;
  }

  static String _escapeXmlAttr(String text) {
    return _escapeXmlText(text).replaceAll('"', '&quot;');
  }

  /// Procesa un párrafo: si no tiene etiquetas, se devuelve tal cual.
  /// Si tiene una etiqueta de lista, se devuelve un párrafo por cada
  /// elemento de esa lista. Si tiene solo variables simples, se
  /// devuelve un único párrafo con el texto ya reemplazado.
  static List<XmlElement> _processParagraph(
    XmlElement paragraph,
    Map<String, String> variables,
    Map<String, List<String>> lists,
  ) {
    final String text = _paragraphText(paragraph);
    final List<String> tags =
        _tagPattern.allMatches(text).map((m) => m.group(1)!).toList();

    if (tags.isEmpty) {
      return [paragraph];
    }

    final XmlElement? pPr = _findChildByLocalName(paragraph, 'pPr');
    final String? listTag = _findListTag(tags, lists);

    if (listTag != null) {
      final String placeholder = '{{$listTag}}';
      final int idx = text.indexOf(placeholder);
      final String prefix = text.substring(0, idx);
      final String suffix = text.substring(idx + placeholder.length);
      final List<String> items = lists[listTag] ?? const [];

      if (items.isEmpty) {
        // Sin elementos: se omite el párrafo para no dejar una
        // viñeta vacía en el documento final.
        return const [];
      }

      return items
          .map((item) => _buildParagraph(pPr, '$prefix$item$suffix'))
          .toList();
    }

    String resolvedText = text;
    variables.forEach((key, value) {
      resolvedText = resolvedText.replaceAll('{{$key}}', value);
    });

    return [_buildParagraph(pPr, resolvedText)];
  }

  static String? _findListTag(
    List<String> tags,
    Map<String, List<String>> lists,
  ) {
    for (final tag in tags) {
      if (lists.containsKey(tag)) return tag;
    }
    return null;
  }

  static XmlElement? _findChildByLocalName(XmlElement element, String name) {
    for (final child in element.childElements) {
      if (child.name.local == name) return child;
    }
    return null;
  }

  /// Concatena el texto de todos los nodos `<w:t>` dentro de [element],
  /// sin importar en cuántos "runs" esté partido (Word suele partir un
  /// mismo texto visible en varios `<w:r>`, por ejemplo por autocorrección).
  static String _paragraphText(XmlElement element) {
    final StringBuffer buffer = StringBuffer();
    void walk(XmlElement e) {
      if (e.name.local == 't') {
        buffer.write(e.innerText);
        return;
      }
      for (final child in e.childElements) {
        walk(child);
      }
    }

    walk(element);
    return buffer.toString();
  }

  /// Construye un párrafo `<w:p>` nuevo con el `pPr` (estilo de
  /// párrafo) de [pPrTemplate] si existe, y un único `<w:r>` con
  /// [text]. Se arma como texto XML y se vuelve a parsear en vez de
  /// usar los constructores de `XmlElement` directamente, para no
  /// depender de la forma exacta de esos constructores.
  static XmlElement _buildParagraph(XmlElement? pPrTemplate, String text) {
    final String pPrXml = pPrTemplate == null ? '' : pPrTemplate.toXmlString();
    final String runXml = _buildRunXml(text);
    final XmlDocument doc = XmlDocument.parse('<w:p>$pPrXml$runXml</w:p>');
    return doc.rootElement;
  }

  static String _buildRunXml(String text) {
    final String escaped = _escapeXmlText(text);
    return '<w:r><w:t xml:space="preserve">$escaped</w:t></w:r>';
  }

  static String _escapeXmlText(String text) {
    return text
        .replaceAll('&', '&amp;')
        .replaceAll('<', '&lt;')
        .replaceAll('>', '&gt;');
  }
}

/// Error al leer o rellenar una plantilla `.docx`.
class DocxTemplateException implements Exception {
  const DocxTemplateException(this.message);

  final String message;

  @override
  String toString() => message;
}
