import 'package:flutter/material.dart';

void main() {
  runApp(const LessonPlanApp());
}

class LessonPlanApp extends StatelessWidget {
  const LessonPlanApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Lesson Plan AI',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2563EB),
          primary: const Color(0xFF2563EB),
          secondary: const Color(0xFF14B8A6),
          surface: Colors.white,
          background: const Color(0xFFF8FAFC),
        ),
        // En Windows suele estar Segoe UI por defecto
        fontFamily: 'Segoe UI',
        cardTheme: const CardThemeData(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(12)),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFFF1F5F9),
          border: const OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(8)),
            borderSide: BorderSide.none,
          ),
          enabledBorder: const OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(8)),
            borderSide: BorderSide.none,
          ),
          focusedBorder: const OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(8)),
            borderSide: BorderSide(
              color: Color(0xFF2563EB),
              width: 2,
            ),
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 14,
          ),
        ),
      ),
      home: const HomeLayout(),
    );
  }
}

/// Layout principal: sidebar izquierda, contenido centro, preview derecha.
class HomeLayout extends StatefulWidget {
  const HomeLayout({super.key});

  @override
  State<HomeLayout> createState() => _HomeLayoutState();
}

class _HomeLayoutState extends State<HomeLayout> {
  int _selectedIndex = 0;

  List<Widget> get _screens => const [
        NewPlanScreen(),
        HistoryScreen(),
        TemplatesScreen(),
        SettingsScreen(),
        SubscriptionScreen(),
      ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          _buildSidebar(),
          Expanded(
            flex: 3,
            child: _buildContentArea(),
          ),
          Expanded(
            flex: 2,
            child: _buildPreviewPanel(),
          ),
        ],
      ),
    );
  }

  Widget _buildSidebar() {
    return Container(
      width: 240,
      color: Colors.white,
      child: Column(
        children: [
          // Header del sidebar
          Container(
            height: 72,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            alignment: Alignment.centerLeft,
            child: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: const Color(0xFF2563EB),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.school,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                const Text(
                  'Lesson Plan AI',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF0F172A),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: NavigationRail(
              // IMPORTANTE: no usar elevation 0, la dejamos en 1
              elevation: 1,
              backgroundColor: Colors.white,
              minWidth: 72,
              groupAlignment: -1.0,
              selectedIndex: _selectedIndex,
              labelType: NavigationRailLabelType.all,
              onDestinationSelected: (index) {
                setState(() {
                  _selectedIndex = index;
                });
              },
              destinations: const [
                NavigationRailDestination(
                  icon: Icon(Icons.add_circle_outline),
                  selectedIcon: Icon(Icons.add_circle),
                  label: Text('Nuevo plan'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.history),
                  label: Text('Historial'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.folder),
                  label: Text('Plantillas'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.settings),
                  label: Text('Configuración'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.card_membership),
                  label: Text('Suscripción'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContentArea() {
    return Container(
      color: const Color(0xFFF8FAFC),
      padding: const EdgeInsets.all(32),
      child: _screens[_selectedIndex],
    );
  }

  Widget _buildPreviewPanel() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header de la barra derecha
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Vista previa',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF0F172A),
                    ),
              ),
              FilledButton.icon(
                onPressed: () {
                  // Más adelante: descarga Word (por ahora solo UI)
                },
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF2563EB),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                ),
                icon: const Icon(Icons.description_outlined),
                label: const Text('Descargar Word'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              padding: const EdgeInsets.all(20),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text(
                      'Plan de Clase: [Tema de ejemplo]',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    SizedBox(height: 16),
                    _SectionPreviewTitle('Objetivos de aprendizaje'),
                    _SectionPreviewBody(
                        '• Objetivo de ejemplo 1\n• Objetivo de ejemplo 2'),
                    SizedBox(height: 12),
                    _SectionPreviewTitle('Actividades de inicio'),
                    _SectionPreviewBody(
                        'Actividad breve de introducción para activar conocimientos previos.'),
                    SizedBox(height: 12),
                    _SectionPreviewTitle('Actividades de desarrollo'),
                    _SectionPreviewBody(
                        'Secuencia de actividades principales de la clase.'),
                    SizedBox(height: 12),
                    _SectionPreviewTitle('Cierre'),
                    _SectionPreviewBody(
                        'Actividad de cierre y reflexión final.'),
                    SizedBox(height: 12),
                    _SectionPreviewTitle('Evaluación'),
                    _SectionPreviewBody(
                        'Descripción de cómo se evaluará el aprendizaje.'),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Título de sección dentro de la vista previa
class _SectionPreviewTitle extends StatelessWidget {
  final String text;
  const _SectionPreviewTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: Color(0xFF0F172A),
      ),
    );
  }
}

/// Cuerpo de texto de sección dentro de la vista previa
class _SectionPreviewBody extends StatelessWidget {
  final String text;
  const _SectionPreviewBody(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 13,
        height: 1.4,
        color: Color(0xFF475569),
      ),
    );
  }
}

// ================== PANTALLAS PLACEHOLDER =====================

class NewPlanScreen extends StatelessWidget {
  const NewPlanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Generar Plan de Clase',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: const Color(0xFF0F172A),
              ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Completa el formulario para generar un plan de clase con IA.',
          style: TextStyle(
            fontSize: 14,
            color: Color(0xFF64748B),
          ),
        ),
        const SizedBox(height: 24),
        const Center(
          child: Text(
            'Aquí irá el formulario completo (próximo paso).',
            style: TextStyle(
              fontSize: 16,
              color: Color(0xFF94A3B8),
            ),
          ),
        ),
      ],
    );
  }
}

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text(
        'Historial',
        style: TextStyle(fontSize: 18, color: Color(0xFF64748B)),
      ),
    );
  }
}

class TemplatesScreen extends StatelessWidget {
  const TemplatesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text(
        'Plantillas',
        style: TextStyle(fontSize: 18, color: Color(0xFF64748B)),
      ),
    );
  }
}

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text(
        'Configuración',
        style: TextStyle(fontSize: 18, color: Color(0xFF64748B)),
      ),
    );
  }
}

class SubscriptionScreen extends StatelessWidget {
  const SubscriptionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text(
        'Suscripción',
        style: TextStyle(fontSize: 18, color: Color(0xFF64748B)),
      ),
    );
  }
}