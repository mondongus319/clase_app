import 'package:flutter/material.dart';
import 'new_plan_controller.dart';
import '../auth/auth_controller.dart';
import '../../widgets/form/labeled_form_field.dart';
import '../../widgets/form/duration_dropdown_field.dart';
import '../../widgets/form/grade_dropdown_field.dart';
import '../../widgets/form/resources_selector.dart';
import '../../widgets/buttons/primary_action_button.dart';
import '../../widgets/preview/preview_panel.dart';

/// Pantalla principal: formulario de creación de plan + vista previa.
/// Toda la lógica vive en NewPlanController; esta clase solo construye UI.
class NewPlanScreen extends StatefulWidget {
  final AuthController authController;

  const NewPlanScreen({super.key, required this.authController});

  @override
  State<NewPlanScreen> createState() => _NewPlanScreenState();
}

class _NewPlanScreenState extends State<NewPlanScreen> {
  late final NewPlanController _controller;

  @override
  void initState() {
    super.initState();
    // El controlador necesita poder pedir un idToken vigente para
    // llamar a la Cloud Function `generatePlan` en nombre del
    // profesor que inició sesión (ver AuthController.getValidIdToken).
    _controller = NewPlanController(getIdToken: widget.authController.getValidIdToken);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _handleGeneratePlan() async {
    await _controller.generatePlan();
    if (!mounted) return;

    final error = _controller.errorMessage;
    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error)),
      );
      return;
    }

    if (_controller.hasGeneratedPlan) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Plan generado. Revisa la vista previa.')),
      );
    }
  }

  Future<void> _handleDownloadWord() async {
    if (!_controller.hasGeneratedPlan) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Genera un plan antes de descargarlo en Word.')),
      );
      return;
    }

    final bool saved = await _controller.downloadWord();
    if (!mounted) return;

    final String? error = _controller.wordExportError;
    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error)));
      return;
    }

    if (saved) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Documento Word generado correctamente.')),
      );
    }
    // Si no hubo error y no se guardó, el usuario canceló el diálogo
    // de "Guardar como": no mostramos ningún mensaje.
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        return LayoutBuilder(
          builder: (context, constraints) {
            final bool isCompact = constraints.maxWidth < 900;

            final formPanel = _buildFormPanel(context);
            final previewPanel = PreviewPanel(
              plan: _controller.previewPlan,
              onDownloadWord: _handleDownloadWord,
            );

            if (isCompact) {
              return SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    SizedBox(height: 640, child: formPanel),
                    const SizedBox(height: 24),
                    SizedBox(height: 640, child: previewPanel),
                  ],
                ),
              );
            }

            return Padding(
              padding: const EdgeInsets.all(24),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 5, child: formPanel),
                  const SizedBox(width: 24),
                  Expanded(flex: 4, child: previewPanel),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildFormPanel(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Form(
        key: _controller.formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.auto_awesome, color: Theme.of(context).colorScheme.primary),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Generar Plan de Clase',
                    style: Theme.of(context).textTheme.headlineMedium,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'Completa la información para que la IA genere el plan perfecto para tu clase.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),

            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    LabeledFormField(
                      label: 'Materia',
                      icon: Icons.menu_book_outlined,
                      controller: _controller.subjectController,
                      hintText: 'Ej: Matemáticas, Ciencias, Español...',
                      validator: _controller.validateSubject,
                    ),
                    const SizedBox(height: 20),

                    LabeledFormField(
                      label: 'Tema de la clase',
                      icon: Icons.edit_outlined,
                      controller: _controller.topicController,
                      hintText: 'Ej: Fracciones, La fotosíntesis...',
                      validator: _controller.validateTopic,
                    ),
                    const SizedBox(height: 20),

                    DurationDropdownField(
                      value: _controller.duration,
                      onChanged: _controller.setDuration,
                      customController: _controller.customDurationController,
                    ),
                    const SizedBox(height: 20),

                    ResourcesSelector(
                      selected: _controller.selectedResources,
                      onToggle: _controller.toggleResource,
                    ),
                    const SizedBox(height: 20),

                    GradeDropdownField(
                      value: _controller.grade,
                      onChanged: _controller.setGrade,
                    ),
                    const SizedBox(height: 20),

                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: LabeledFormField(
                            label: 'Grupo / sección (opcional)',
                            icon: Icons.groups_outlined,
                            controller: _controller.groupController,
                            hintText: 'Ej: B, 401...',
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: LabeledFormField(
                            label: 'N.° de estudiantes (opcional)',
                            icon: Icons.person_outline,
                            controller: _controller.studentsCountController,
                            hintText: 'Ej: 25',
                            keyboardType: TextInputType.number,
                            validator: _controller.validateStudentsCount,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    LabeledFormField(
                      label: 'Instrucciones adicionales para la IA (opcional)',
                      icon: Icons.tips_and_updates_outlined,
                      controller: _controller.additionalInstructionsController,
                      hintText:
                          'Ej: el grupo tiene estudiantes con necesidades '
                          'especiales, enfócate en trabajo colaborativo...',
                      maxLines: 3,
                    ),
                    const SizedBox(height: 28),

                    PrimaryActionButton(
                      label: 'Generar con IA',
                      icon: Icons.auto_awesome,
                      isLoading: _controller.isGenerating,
                      loadingLabel: 'Generando...',
                      onPressed: _handleGeneratePlan,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
