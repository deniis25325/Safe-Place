import 'package:flutter/material.dart';
import 'package:safe_place/shared/widgets/safe_place_surface_card.dart';

class AuthHeroPanel extends StatelessWidget {
  const AuthHeroPanel({super.key});

  @override
  Widget build(BuildContext context) {
    return const SafePlaceSurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _HeroBullet(
            title: 'Zonas de riesgo visibles',
            description:
                'Una vista inicial para comparar barrios con mayor o menor criminalidad.',
          ),
          SizedBox(height: 14),
          _HeroBullet(
            title: 'Arquitectura lista para crecer',
            description:
                'Separada por features para integrar servicios reales sin rehacer la interfaz.',
          ),
          SizedBox(height: 14),
          _HeroBullet(
            title: 'Demo inmediata',
            description:
                'Puedes entrar con la cuenta de ejemplo o crear un usuario nuevo para mostrar el flujo.',
          ),
        ],
      ),
    );
  }
}

class _HeroBullet extends StatelessWidget {
  const _HeroBullet({required this.title, required this.description});

  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 14,
          height: 14,
          margin: const EdgeInsets.only(top: 4),
          decoration: BoxDecoration(
            color: theme.colorScheme.secondary,
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: theme.textTheme.titleMedium),
              const SizedBox(height: 4),
              Text(description, style: theme.textTheme.bodyMedium),
            ],
          ),
        ),
      ],
    );
  }
}
