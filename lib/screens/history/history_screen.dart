import 'package:flutter/material.dart';
import '../../widgets/common/coming_soon_placeholder.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ComingSoonPlaceholder(
      title: 'Historial',
      message: 'Aquí podrás consultar los planes de clase generados anteriormente.',
      icon: Icons.history_outlined,
    );
  }
}