import 'package:flutter/material.dart';
import '../../screens/new_plan_screen.dart';
import '../../screens/history_screen.dart';
import '../../screens/templates_screen.dart';
import '../../screens/settings_screen.dart';
import '../../screens/subscription_screen.dart';

class HomeLayout extends StatefulWidget {
  const HomeLayout({super.key});

  @override
  State<HomeLayout> createState() => _HomeLayoutState();
}

class _HomeLayoutState extends State<HomeLayout> {
  int _selectedIndex = 0;

  final List<Widget> _screens = [
    const NewPlanScreen(),
    const HistoryScreen(),
    const TemplatesScreen(),
    const SettingsScreen(),
    const SubscriptionScreen(),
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
    return NavigationRail(
      backgroundColor: Colors.white,
      elevation: 0,
      minWidth: 220,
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
      selectedIndex: _selectedIndex,
      onDestinationSelected: (index) {
        setState(() {
          _selectedIndex = index;
        });
      },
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
          Text(
            'Vista Previa',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF1E293B),
                ),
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
              child: const Center(
                child: Text(
                  'Aquí se mostrará\nla vista previa del plan',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Color(0xFF94A3B8),
                    fontSize: 14,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}