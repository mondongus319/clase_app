import 'package:flutter/material.dart';
import '../../widgets/common/coming_soon_placeholder.dart';

class TemplatesScreen extends StatelessWidget {
  const TemplatesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ComingSoonPlaceholder(
      title: 'Plantillas',
      message: 'Próximamente podrás elegir plantillas prediseñadas para tus planes.',
      icon: Icons.description_outlined,
    );
  }
}