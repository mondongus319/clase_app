import 'package:flutter/material.dart';

class AppSidebar extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onItemSelected;

  const AppSidebar({
    super.key,
    required this.selectedIndex,
    required this.onItemSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).colorScheme.surface,
      child: Container(
        width: 250,
        decoration: BoxDecoration(
          border: Border(
            right: BorderSide(
              color: Theme.of(context).dividerColor,
            ),
          ),
        ),
        child: Column(
          children: [
            _buildBrand(context),

            const SizedBox(height: 32),

            Expanded(
              child: Column(
                children: [
                  _buildNavigationItem(
                    context,
                    icon: Icons.home_outlined,
                    selectedIcon: Icons.home,
                    label: 'Inicio',
                    index: 0,
                  ),

                  _buildNavigationItem(
                    context,
                    icon: Icons.add_circle_outline,
                    selectedIcon: Icons.add_circle,
                    label: 'Crear',
                    index: 1,
                  ),

                  _buildNavigationItem(
                    context,
                    icon: Icons.history_outlined,
                    selectedIcon: Icons.history,
                    label: 'Recientes',
                    index: 2,
                  ),
                ],
              ),
            ),

            _buildNavigationItem(
              context,
              icon: Icons.settings_outlined,
              selectedIcon: Icons.settings,
              label: 'Ajustes',
              index: 3,
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildBrand(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: colorScheme.primary,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.auto_awesome,
              color: Colors.white,
              size: 21,
            ),
          ),

          const SizedBox(width: 12),

          Text(
            'AyudaProfes',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavigationItem(
    BuildContext context, {
    required IconData icon,
    required IconData selectedIcon,
    required String label,
    required int index,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    final bool selected = selectedIndex == index;

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 3,
      ),
      child: Material(
        color: Colors.transparent,
        child: ListTile(
          selected: selected,
          selectedTileColor: colorScheme.primaryContainer,
          selectedColor: colorScheme.onPrimaryContainer,

          leading: Icon(
            selected ? selectedIcon : icon,
          ),

          title: Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.w500,
            ),
          ),

          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),

          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
          ),

          onTap: () => onItemSelected(index),
        ),
      ),
    );
  }
}