import 'package:flutter/material.dart';
import '../../utils/constants.dart';

/// Menú lateral principal de PlanIA.
class AppSidebar extends StatelessWidget {
  final SidebarSection selected;
  final ValueChanged<SidebarSection> onSectionSelected;
  final String userEmail;
  final VoidCallback onSignOut;

  const AppSidebar({
    super.key,
    required this.selected,
    required this.onSectionSelected,
    required this.userEmail,
    required this.onSignOut,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 260,
      constraints: const BoxConstraints(minWidth: 220),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        border: Border(
          right: BorderSide(color: Theme.of(context).dividerColor),
        ),
      ),
      child: Column(
        children: [
          _buildBrand(context),
          const SizedBox(height: 20),

          // Zona de navegación: si el contenido no cabe en la altura
          // disponible, se desplaza internamente en vez de desbordarse.
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  _buildNavItem(
                    context,
                    section: SidebarSection.newPlan,
                    icon: Icons.add_circle_outline,
                    selectedIcon: Icons.add_circle,
                    label: 'Nuevo Plan',
                  ),
                  _buildNavItem(
                    context,
                    section: SidebarSection.history,
                    icon: Icons.history_outlined,
                    selectedIcon: Icons.history,
                    label: 'Historial',
                  ),
                  _buildNavItem(
                    context,
                    section: SidebarSection.templates,
                    icon: Icons.description_outlined,
                    selectedIcon: Icons.description,
                    label: 'Plantillas',
                  ),
                  _buildNavItem(
                    context,
                    section: SidebarSection.settings,
                    icon: Icons.settings_outlined,
                    selectedIcon: Icons.settings,
                    label: 'Configuración',
                  ),
                  _buildNavItem(
                    context,
                    section: SidebarSection.subscription,
                    icon: Icons.workspace_premium_outlined,
                    selectedIcon: Icons.workspace_premium,
                    label: 'Suscripción',
                  ),
                ],
              ),
            ),
          ),

          // Zona inferior fija: tarjeta Premium + perfil de usuario.
          _buildPremiumCard(context),
          const SizedBox(height: 12),
          _buildUserProfile(context),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildBrand(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.auto_awesome, color: Colors.white, size: 21),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppConstants.appName,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                Text(
                  AppConstants.appTagline,
                  style: Theme.of(context).textTheme.bodyMedium,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem(
    BuildContext context, {
    required SidebarSection section,
    required IconData icon,
    required IconData selectedIcon,
    required String label,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    final bool isSelected = selected == section;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
      child: Material(
        color: Colors.transparent,
        child: ListTile(
          selected: isSelected,
          selectedTileColor: colorScheme.primary,
          selectedColor: Colors.white,
          leading: Icon(isSelected ? selectedIcon : icon),
          title: Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 14),
          onTap: () => onSectionSelected(section),
        ),
      ),
    );
  }

  Widget _buildPremiumCard(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: colorScheme.primaryContainer,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.diamond_outlined, color: colorScheme.onPrimaryContainer),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Plan Premium',
                    style: Theme.of(context).textTheme.titleMedium,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'Aprovecha todas las funciones avanzadas con IA.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () => onSectionSelected(SidebarSection.subscription),
                child: const Text('Ver beneficios'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUserProfile(BuildContext context) {
    final String initial = userEmail.isNotEmpty ? userEmail[0].toUpperCase() : '?';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          CircleAvatar(child: Text(initial)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              userEmail,
              style: Theme.of(context).textTheme.titleMedium,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          IconButton(
            tooltip: 'Cerrar sesión',
            icon: const Icon(Icons.logout_outlined, size: 20),
            onPressed: onSignOut,
          ),
        ],
      ),
    );
  }
}