import 'package:flutter/material.dart';
import '../../widgets/common/coming_soon_placeholder.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ComingSoonPlaceholder(
      title: 'Configuración',
      message: 'Aquí podrás ajustar las preferencias de la aplicación.',
      icon: Icons.settings_outlined,
    );
  }
}