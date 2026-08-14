import 'package:flutter/material.dart';
import '../screens/new_plan/new_plan_screen.dart';
import '../screens/history/history_screen.dart';
import '../screens/templates/templates_screen.dart';
import '../screens/settings/settings_screen.dart';
import '../screens/subscription/subscription_screen.dart';
import '../utils/constants.dart';
import '../widgets/sidebar/app_sidebar.dart';

/// Contenedor principal: sidebar fijo + contenido dinámico según sección.
class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  SidebarSection _selected = SidebarSection.newPlan;

  Widget _screenFor(SidebarSection section) {
    switch (section) {
      case SidebarSection.newPlan:
        return const NewPlanScreen();
      case SidebarSection.history:
        return const HistoryScreen();
      case SidebarSection.templates:
        return const TemplatesScreen();
      case SidebarSection.settings:
        return const SettingsScreen();
      case SidebarSection.subscription:
        return const SubscriptionScreen();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          AppSidebar(
            selected: _selected,
            onSectionSelected: (section) {
              setState(() => _selected = section);
            },
          ),
          Expanded(
            child: _screenFor(_selected),
          ),
        ],
      ),
    );
  }
}