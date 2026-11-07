import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/lesson_plan.dart';
import 'ai_service.dart';

/// Implementación de [AIService] que llama a la Cloud Function
/// `generatePlan` (ver `functions/index.js`) en vez de hablar
/// directamente con Gemini.
///
/// Esta es la forma "de producción" de generar planes: la clave real
/// de Gemini vive solo en el servidor, nunca compilada dentro de la
/// app de Windows. Cada solicitud se identifica con el idToken de
/// Firebase del profesor que inició sesión (header `Authorization:
/// Bearer <idToken>`), así el servidor sabe quién la está pidiendo.
///
/// Se activa automáticamente cuando `NewPlanController` detecta
/// `GENERATE_PLAN_URL` en tiempo de compilación (ver
/// `_resolveDefaultAIService` en `new_plan_controller.dart`). Requiere
/// una sesión de Firebase activa: si [getIdToken] lanza (por ejemplo,
/// la sesión expiró y no se pudo renovar), la generación falla con un
/// mensaje claro en vez de quedarse colgada.
class CloudAIService implements AIService {
  CloudAIService({
    required String functionUrl,
    required Future<String> Function() getIdToken,
    http.Client? httpClient,
  })  : _functionUrl = functionUrl,
        _getIdToken = getIdToken,
        _httpClient = httpClient ?? http.Client();

  final String _functionUrl;
  final Future<String> Function() _getIdToken;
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
    final String idToken;
    try {
      idToken = await _getIdToken();
    } catch (_) {
      throw AIServiceException(
        'Tu sesión expiró. Cierra sesión y vuelve a iniciarla para generar '
        'un plan.',
      );
    }

    final http.Response response;
    try {
      response = await _httpClient.post(
        Uri.parse(_functionUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $idToken',
        },
        body: jsonEncode({
          'subject': subject,
          'topic': topic,
          'duration': duration,
          'resources': resources,
          'courseInformation': courseInformation,
          'additionalInstructions': additionalInstructions,
        }),
      );
    } on Exception catch (e) {
      throw AIServiceException('No se pudo contactar al servidor: $e');
    }

    Map<String, dynamic> decoded;
    try {
      decoded =
          jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
    } on FormatException {
      throw AIServiceException(
        'El servidor respondió algo inesperado (${response.statusCode}).',
      );
    }

    if (response.statusCode != 200) {
      final String message = decoded['error'] as String? ??
          'El servidor respondió con un error (${response.statusCode}).';
      throw AIServiceException(message);
    }

    return LessonPlan(
      subject: subject,
      topic: topic,
      duration: duration,
      resources: resources,
      courseInformation: courseInformation,
      objectives: _stringList(decoded['objectives']),
      introductionActivities: _stringList(decoded['introductionActivities']),
      developmentActivities: _stringList(decoded['developmentActivities']),
      closingActivities: _stringList(decoded['closingActivities']),
      evaluation: _stringList(decoded['evaluation']),
    );
  }

  List<String> _stringList(dynamic value) {
    if (value is! List) return const [];
    return value.map((e) => e.toString()).toList();
  }
}
