import 'package:flutter/material.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Buenos días 👋',
            style: Theme.of(context).textTheme.titleMedium,
          ),

          const SizedBox(height: 8),

          Text(
            '¿Qué quieres crear hoy?',
            style: Theme.of(context).textTheme.displayLarge,
          ),

          const SizedBox(height: 12),

          Text(
            'Herramientas para ayudarte a trabajar de forma sencilla.',
            style: Theme.of(context).textTheme.bodyLarge,
          ),

          const SizedBox(height: 40),

          Text(
            'Comenzar',
            style: Theme.of(context).textTheme.titleLarge,
          ),

          const SizedBox(height: 20),

          Wrap(
            spacing: 20,
            runSpacing: 20,
            children: [
              _HomeActionCard(
                icon: Icons.description_outlined,
                title: 'Crear documento',
                description: 'Empieza un documento desde cero.',
                onTap: () {},
              ),

              _HomeActionCard(
                icon: Icons.auto_awesome_outlined,
                title: 'Generar contenido',
                description: 'Crea contenido de forma rápida.',
                onTap: () {},
              ),

              _HomeActionCard(
                icon: Icons.build_outlined,
                title: 'Herramientas',
                description: 'Explora herramientas disponibles.',
                onTap: () {},
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HomeActionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final VoidCallback onTap;

  const _HomeActionCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return SizedBox(
      width: 280,
      child: Card(
        elevation: 0,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    icon,
                    color: colorScheme.onPrimaryContainer,
                  ),
                ),

                const SizedBox(height: 20),

                Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium,
                ),

                const SizedBox(height: 8),

                Text(
                  description,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

