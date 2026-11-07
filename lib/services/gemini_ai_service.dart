import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/lesson_plan.dart';
import 'ai_service.dart';

/// Implementación real de [AIService] usando la API REST de Gemini
/// (Google AI Studio / `generativelanguage.googleapis.com`).
///
/// ── Etapa 7 · IMPORTANTE ──────────────────────────────────────────
/// Esta clase se activa automáticamente cuando `NewPlanController`
/// detecta una API key de Gemini disponible en tiempo de compilación
/// (ver `_resolveDefaultAIService` en `new_plan_controller.dart`). Sin
/// key configurada, la app sigue usando `MockAIService` exactamente
/// como hasta ahora — no hace falta tocar código para activarla ni
/// para volver al mock.
///
/// Cómo activarla:
/// 1. Crea una API key gratuita en https://aistudio.google.com/apikey
/// 2. Nunca la escribas directamente en el código ni la subas al
///    repositorio. Guárdala en un archivo local `env.json` (en la raíz
///    del proyecto, ya excluido en `.gitignore`):
///      { "GEMINI_API_KEY": "tu_key_aqui" }
///    Puedes copiar `env.example.json` como punto de partida.
/// 3. Ejecuta la app pasándole ese archivo:
///      flutter run -d windows --dart-define-from-file=env.json
///    (Para una prueba rápida sin archivo también sirve:
///      flutter run -d windows --dart-define=GEMINI_API_KEY=tu_key_aqui )
///
/// El nombre del modelo (ver [_defaultModel]) puede quedar
/// desactualizado con el tiempo porque Google libera modelos nuevos
/// seguido: revisa la lista vigente en
/// https://ai.google.dev/gemini-api/docs/models antes de usar esto en
/// producción, y ajusta el parámetro `model` si hace falta.
class GeminiAIService implements AIService {
  GeminiAIService({
    required String apiKey,
    String model = _defaultModel,
    http.Client? httpClient,
  })  : _apiKey = apiKey,
        _model = model,
        _httpClient = httpClient ?? http.Client();

  /// Modelo económico y rápido, adecuado para generar texto
  /// estructurado corto como un plan de clase. Revisar vigencia en
  /// https://ai.google.dev/gemini-api/docs/models
  static const String _defaultModel = 'gemini-3.5-flash-lite';

  static const String _baseUrl =
      'https://generativelanguage.googleapis.com/v1beta/models';

  /// Límite defensivo de tokens de salida para mantener el costo y el
  /// tiempo de respuesta acotados: un plan de clase no necesita más.
  static const int _maxOutputTokens = 800;

  final String _apiKey;
  final String _model;
  final http.Client _httpClient;

  @override
  Future<LessonPlan> generatePlan({
    required String subject,
    required String topic,
    required String duration,
    required List<String> resources,
    required String courseInformation,
    required String additionalInstructions,
  }) async {
    final uri = Uri.parse('$_baseUrl/$_model:generateContent?key=$_apiKey');

    final http.Response response;
    try {
      response = await _httpClient.post(
        uri,
        headers: const {'Content-Type': 'application/json'},
        body: jsonEncode(_buildRequestBody(
          subject: subject,
          topic: topic,
          duration: duration,
          resources: resources,
          courseInformation: courseInformation,
          additionalInstructions: additionalInstructions,
        )),
      );
    } on Exception catch (e) {
      throw AIServiceException('No se pudo contactar a Gemini: $e');
    }

    if (response.statusCode != 200) {
      throw AIServiceException(
        'Gemini respondió con un error (${response.statusCode}): '
        '${response.body}',
      );
    }

    final Map<String, dynamic> decoded =
        jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;

    final Map<String, dynamic> planJson = _parsePlanJson(_extractText(decoded));

    return LessonPlan(
      subject: subject,
      topic: topic,
      duration: duration,
      resources: resources,
      courseInformation: courseInformation,
      objectives: _stringList(planJson['objectives']),
      introductionActivities: _stringList(planJson['introductionActivities']),
      developmentActivities: _stringList(planJson['developmentActivities']),
      closingActivities: _stringList(planJson['closingActivities']),
      evaluation: _stringList(planJson['evaluation']),
    );
  }

  Map<String, dynamic> _buildRequestBody({
    required String subject,
    required String topic,
    required String duration,
    required List<String> resources,
    required String courseInformation,
    required String additionalInstructions,
  }) {
    final String resourcesText =
        resources.isEmpty ? 'No especificados' : resources.join(', ');
    final String courseInfoText =
        courseInformation.isEmpty ? 'No especificada' : courseInformation;
    // Línea opcional: solo se agrega al prompt si el profesor escribió
    // algo en "Instrucciones adicionales para la IA".
    final String additionalInstructionsLine =
        additionalInstructions.trim().isEmpty
            ? ''
            : '- Instrucciones adicionales del profesor: '
                '${additionalInstructions.trim()}\n';

    final String prompt =
        'Eres un asistente experto en pedagogía que ayuda a profesores a '
        'construir planes de clase.\n\n'
        'Genera el contenido de un plan de clase con estos datos:\n'
        '- Materia: $subject\n'
        '- Tema: $topic\n'
        '- Duración: $duration\n'
        '- Recursos disponibles: $resourcesText\n'
        '- Información del curso/grado: $courseInfoText\n'
        '$additionalInstructionsLine\n'
        'Responde ÚNICAMENTE con un objeto JSON válido (sin texto '
        'adicional, sin markdown, sin bloques de código), con '
        'exactamente estas claves, cada una con una lista de 2 a 4 '
        'strings en español, redactados en tono profesional y claro '
        'para un profesor:\n\n'
        '{\n'
        '  "objectives": [...],\n'
        '  "introductionActivities": [...],\n'
        '  "developmentActivities": [...],\n'
        '  "closingActivities": [...],\n'
        '  "evaluation": [...]\n'
        '}';

    return {
      'contents': [
        {
          'role': 'user',
          'parts': [
            {'text': prompt},
          ],
        },
      ],
      'generationConfig': {
        'temperature': 0.7,
        'maxOutputTokens': _maxOutputTokens,
        'responseMimeType': 'application/json',
      },
    };
  }

  String _extractText(Map<String, dynamic> decoded) {
    try {
      final candidates = decoded['candidates'] as List<dynamic>;
      final content = candidates.first['content'] as Map<String, dynamic>;
      final parts = content['parts'] as List<dynamic>;
      return parts.first['text'] as String;
    } catch (_) {
      throw AIServiceException(
        'No se pudo leer la respuesta de Gemini. Respuesta cruda: $decoded',
      );
    }
  }

  Map<String, dynamic> _parsePlanJson(String rawText) {
    // Defensa extra por si el modelo igual envuelve la respuesta en un
    // bloque ```json ... ``` a pesar de habérselo pedido en texto plano.
    final String cleaned = rawText
        .trim()
        .replaceFirst(RegExp(r'^```json'), '')
        .replaceFirst(RegExp(r'^```'), '')
        .replaceFirst(RegExp(r'```$'), '')
        .trim();

    try {
      return jsonDecode(cleaned) as Map<String, dynamic>;
    } on FormatException {
      throw AIServiceException('Gemini no devolvió un JSON válido: $cleaned');
    }
  }

  List<String> _stringList(dynamic value) {
    if (value is! List) return const [];
    return value.map((e) => e.toString()).toList();
  }
}
