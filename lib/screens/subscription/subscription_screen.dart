import 'package:flutter/material.dart';
import '../../widgets/common/coming_soon_placeholder.dart';

class SubscriptionScreen extends StatelessWidget {
  const SubscriptionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ComingSoonPlaceholder(
      title: 'Suscripción',
      message: 'Aquí verás el estado de tu plan y los beneficios disponibles.',
      icon: Icons.workspace_premium_outlined,
    );
  }
}