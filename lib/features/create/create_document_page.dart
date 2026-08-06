import 'package:flutter/material.dart';

class CreateDocumentPage extends StatefulWidget {
  const CreateDocumentPage({super.key});

  @override
  State<CreateDocumentPage> createState() => _CreateDocumentPageState();
}

class _CreateDocumentPageState extends State<CreateDocumentPage> {
  final TextEditingController _subjectController = TextEditingController();
  final TextEditingController _topicController = TextEditingController();
  final TextEditingController _gradeController = TextEditingController();
  final TextEditingController _additionalInfoController =
      TextEditingController();

  String _duration = '1 hora';

  final Set<String> _selectedResources = {};

  bool _generated = false;

  final List<String> _resources = [
    'Tablero',
    'Computador',
    'Internet',
    'Proyector',
    'Material impreso',
    'Otro',
  ];

  @override
  void dispose() {
    _subjectController.dispose();
    _topicController.dispose();
    _gradeController.dispose();
    _additionalInfoController.dispose();
    super.dispose();
  }

  void _generateDocument() {
    setState(() {
      _generated = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final bool compact = constraints.maxWidth < 950;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(context),

              const SizedBox(height: 28),

              if (compact)
                Column(
                  children: [
                    _buildContextPanel(context),
                    const SizedBox(height: 24),
                    _buildPreviewPanel(context),
                  ],
                )
              else
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 4,
                      child: _buildContextPanel(context),
                    ),
                    const SizedBox(width: 24),
                    Expanded(
                      flex: 6,
                      child: _buildPreviewPanel(context),
                    ),
                  ],
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Crear documento',
          style: Theme.of(context).textTheme.headlineLarge,
        ),
        const SizedBox(height: 8),
        Text(
          'Define el contexto y construye tu documento paso a paso.',
          style: Theme.of(context).textTheme.bodyLarge,
        ),
      ],
    );
  }

  Widget _buildContextPanel(BuildContext context) {
    return _Panel(
      title: 'Contexto',
      subtitle: 'Cuéntanos qué necesitas preparar.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildLabel('Materia'),
          const SizedBox(height: 8),
          TextField(
            controller: _subjectController,
            decoration: const InputDecoration(
              hintText: 'Ej. Matemáticas',
            ),
          ),

          const SizedBox(height: 20),

          _buildLabel('Tema'),
          const SizedBox(height: 8),
          TextField(
            controller: _topicController,
            decoration: const InputDecoration(
              hintText: 'Ej. Ecuaciones lineales',
            ),
          ),

          const SizedBox(height: 20),

          _buildLabel('Duración'),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            initialValue: _duration,
            decoration: const InputDecoration(),
            items: const [
              DropdownMenuItem(
                value: '30 minutos',
                child: Text('30 minutos'),
              ),
              DropdownMenuItem(
                value: '1 hora',
                child: Text('1 hora'),
              ),
              DropdownMenuItem(
                value: '2 horas',
                child: Text('2 horas'),
              ),
              DropdownMenuItem(
                value: 'Media jornada',
                child: Text('Media jornada'),
              ),
              DropdownMenuItem(
                value: 'Jornada completa',
                child: Text('Jornada completa'),
              ),
            ],
            onChanged: (value) {
              if (value == null) return;

              setState(() {
                _duration = value;
              });
            },
          ),

          const SizedBox(height: 24),

          _buildLabel('Recursos disponibles'),
          const SizedBox(height: 8),

          ..._resources.map(
            (resource) {
              return CheckboxListTile(
                value: _selectedResources.contains(resource),
                title: Text(resource),
                contentPadding: EdgeInsets.zero,
                dense: true,
                controlAffinity: ListTileControlAffinity.leading,
                onChanged: (selected) {
                  setState(() {
                    if (selected == true) {
                      _selectedResources.add(resource);
                    } else {
                      _selectedResources.remove(resource);
                    }
                  });
                },
              );
            },
          ),

          const SizedBox(height: 16),

          _buildLabel('Curso / grado'),
          const SizedBox(height: 8),
          TextField(
            controller: _gradeController,
            decoration: const InputDecoration(
              hintText: 'Ej. Noveno',
            ),
          ),

          const SizedBox(height: 20),

          _buildLabel('Información adicional'),
          const SizedBox(height: 8),
          TextField(
            controller: _additionalInfoController,
            maxLines: 4,
            decoration: const InputDecoration(
              hintText: 'Agrega cualquier información que debamos considerar...',
              alignLabelWithHint: true,
            ),
          ),

          const SizedBox(height: 28),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _generateDocument,
              icon: const Icon(Icons.auto_awesome),
              label: const Text('Generar con IA'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPreviewPanel(BuildContext context) {
    return _Panel(
      title: 'Vista previa',
      subtitle: _generated
          ? 'Revisa y ajusta el contenido generado.'
          : 'Aquí aparecerá tu documento.',
      child: _generated
          ? _buildGeneratedDocument(context)
          : _buildEmptyPreview(context),
    );
  }

  Widget _buildEmptyPreview(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      constraints: const BoxConstraints(
        minHeight: 500,
      ),
      width: double.infinity,
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Theme.of(context).dividerColor,
        ),
      ),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.description_outlined,
                size: 52,
                color: colorScheme.outline,
              ),
              const SizedBox(height: 16),
              Text(
                'Tu documento aparecerá aquí',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Text(
                'Completa el contexto y selecciona "Generar con IA".',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGeneratedDocument(BuildContext context) {
    final subject = _subjectController.text.trim();
    final topic = _topicController.text.trim();
    final grade = _gradeController.text.trim();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                topic.isEmpty ? 'Documento generado' : topic,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
            ),
            IconButton(
              tooltip: 'Editar',
              onPressed: () {},
              icon: const Icon(Icons.edit_outlined),
            ),
            IconButton(
              tooltip: 'Deshacer',
              onPressed: () {},
              icon: const Icon(Icons.undo),
            ),
            IconButton(
              tooltip: 'Rehacer',
              onPressed: () {},
              icon: const Icon(Icons.redo),
            ),
          ],
        ),

        const Divider(height: 32),

        _PreviewSection(
          title: 'Información',
          child: Text(
            [
              if (subject.isNotEmpty) 'Materia: $subject',
              if (grade.isNotEmpty) 'Curso / grado: $grade',
              'Duración: $_duration',
            ].join('\n'),
          ),
        ),

        _PreviewSection(
          title: 'Objetivo',
          child: const Text(
            'Desarrollar una actividad de aprendizaje relacionada '
            'con el tema seleccionado, considerando el contexto '
            'y los recursos disponibles.',
          ),
        ),

        _PreviewSection(
          title: 'Actividad',
          child: const Text(
            '1. Introducción al tema.\n'
            '2. Desarrollo de la actividad.\n'
            '3. Ejercicio práctico.\n'
            '4. Cierre y reflexión.',
          ),
        ),

        _PreviewSection(
          title: 'Recursos',
          child: Text(
            _selectedResources.isEmpty
                ? 'No se especificaron recursos.'
                : _selectedResources.join(', '),
          ),
        ),

        const SizedBox(height: 24),

        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            OutlinedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.save_outlined),
              label: const Text('Guardar'),
            ),
            const SizedBox(width: 12),
            ElevatedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.download_outlined),
              label: const Text('Exportar'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontWeight: FontWeight.w600,
      ),
    );
  }
}

class _Panel extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget child;

  const _Panel({
    required this.title,
    required this.subtitle,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 24),
            child,
          ],
        ),
      ),
    );
  }
}

class _PreviewSection extends StatelessWidget {
  final String title;
  final Widget child;

  const _PreviewSection({
    required this.title,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }
}