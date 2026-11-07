import 'package:flutter/material.dart';
import '../screens/auth/auth_controller.dart';
import '../screens/new_plan/new_plan_screen.dart';
import '../screens/history/history_screen.dart';
import '../screens/templates/templates_screen.dart';
import '../screens/settings/settings_screen.dart';
import '../screens/subscription/subscription_screen.dart';
import '../utils/constants.dart';
import '../widgets/sidebar/app_sidebar.dart';

/// Contenedor principal: sidebar fijo + contenido dinámico según sección.
/// Solo se construye cuando AuthGate ya confirmó que hay una sesión
/// activa; por eso recibe [authController] en vez de crear el suyo.
class AppShell extends StatefulWidget {
  final AuthController authController;

  const AppShell({super.key, required this.authController});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  SidebarSection _selected = SidebarSection.newPlan;

  Widget _screenFor(SidebarSection section) {
    switch (section) {
      case SidebarSection.newPlan:
        return NewPlanScreen(authController: widget.authController);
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
            userEmail: widget.authController.session?.email ?? '',
            onSignOut: widget.authController.signOut,
          ),
          Expanded(
            child: _screenFor(_selected),
          ),
        ],
      ),
    );
  }
}