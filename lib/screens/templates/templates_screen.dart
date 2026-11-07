import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';

import 'templates_controller.dart';
import '../../widgets/buttons/outline_action_button.dart';
import '../../widgets/buttons/primary_action_button.dart';

/// Pantalla "Plantillas": permite subir la plantilla Word de la
/// institución del profesor para que los planes se exporten con su
/// formato, o volver a la plantilla por defecto de PlanIA.
class TemplatesScreen extends StatefulWidget {
  const TemplatesScreen({super.key});

  @override
  State<TemplatesScreen> createState() => _TemplatesScreenState();
}

class _TemplatesScreenState extends State<TemplatesScreen> {
  late final TemplatesController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TemplatesController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _pickTemplate() async {
    final XFile? file = await openFile(
      acceptedTypeGroups: const [
        XTypeGroup(label: 'Documento Word', extensions: ['docx']),
      ],
    );
    if (file == null) return;

    final bytes = await file.readAsBytes();
    await _controller.setCustomTemplate(bytes);
    if (!mounted) return;

    final String? error = _controller.errorMessage;
    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error)));
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Plantilla de tu institución guardada correctamente.')),
    );
  }

  Future<void> _removeTemplate() async {
    await _controller.removeCustomTemplate();
    if (!mounted) return;

    final String? error = _controller.errorMessage;
    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error)));
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Se volvió a la plantilla de PlanIA.')),
    );
  }

  Future<void> _downloadSample() async {
    final bool saved = await _controller.downloadSampleTemplate();
    if (!mounted) return;

    final String? error = _controller.errorMessage;
    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error)));
      return;
    }
    if (saved) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Plantilla de ejemplo guardada. Ábrela en Word, agrégale el diseño '
            'de tu institución sin borrar las etiquetas {{...}}, y luego súbela aquí.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        if (_controller.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        final colorScheme = Theme.of(context).colorScheme;

        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.description_outlined,
                    size: 56,
                    color: colorScheme.primary,
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Plantilla de tu institución',
                    style: Theme.of(context).textTheme.headlineMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _controller.hasCustomTemplate
                        ? 'Estás usando la plantilla Word de tu institución: los '
                            'planes que generes se exportarán con ese formato.'
                        : 'Por ahora usas la plantilla por defecto de PlanIA. Sube '
                            'la de tu colegio (un .docx con etiquetas como '
                            '{{materia}} y {{objetivos}}) para que los planes se '
                            'exporten con su formato.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 28),
                  PrimaryActionButton(
                    label: _controller.hasCustomTemplate
                        ? 'Reemplazar plantilla'
                        : 'Subir plantilla de mi institución',
                    icon: Icons.upload_file_outlined,
                    isLoading: _controller.isBusy,
                    onPressed: _pickTemplate,
                  ),
                  const SizedBox(height: 12),
                  OutlineActionButton(
                    label: 'Descargar plantilla de ejemplo',
                    icon: Icons.download_outlined,
                    onPressed: _controller.isBusy ? null : _downloadSample,
                  ),
                  if (_controller.hasCustomTemplate) ...[
                    const SizedBox(height: 12),
                    TextButton.icon(
                      onPressed: _controller.isBusy ? null : _removeTemplate,
                      icon: const Icon(Icons.restore_outlined),
                      label: const Text('Volver a la plantilla de PlanIA'),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
