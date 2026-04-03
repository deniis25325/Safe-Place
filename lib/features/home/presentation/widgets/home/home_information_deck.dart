import 'package:flutter/material.dart';
import 'package:safe_place/core/config/app_config.dart';
import 'package:safe_place/core/theme/app_colors.dart';
import 'package:safe_place/features/home/domain/models/crime_zone.dart';
import 'package:safe_place/features/home/presentation/widgets/crime_zone_card.dart';
import 'package:safe_place/features/home/presentation/widgets/risk_legend.dart';
import 'package:safe_place/shared/widgets/safe_place_surface_card.dart';

class HomeInformationDeck extends StatelessWidget {
  const HomeInformationDeck({
    super.key,
    required this.visibleZones,
    required this.selectedZone,
    required this.onZoneSelected,
    required this.highRiskCount,
    required this.mediumRiskCount,
    required this.lowRiskCount,
  });

  final List<CrimeZone> visibleZones;
  final CrimeZone? selectedZone;
  final ValueChanged<String> onZoneSelected;
  final int highRiskCount;
  final int mediumRiskCount;
  final int lowRiskCount;

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: SafePlaceSurfaceCard(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Detalle',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                Text(
                  '${visibleZones.length} resultados',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: AppColors.surfaceMuted,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const TabBar(
                indicator: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.all(Radius.circular(16)),
                ),
                tabs: [
                  Tab(text: 'Resumen'),
                  Tab(text: 'Zonas'),
                  Tab(text: 'Plan'),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Expanded(
              child: TabBarView(
                children: [
                  _SummaryTab(
                    selectedZone: selectedZone,
                    highRiskCount: highRiskCount,
                    mediumRiskCount: mediumRiskCount,
                    lowRiskCount: lowRiskCount,
                  ),
                  _ZonesTab(
                    visibleZones: visibleZones,
                    selectedZone: selectedZone,
                    onZoneSelected: onZoneSelected,
                  ),
                  const _PlanTab(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryTab extends StatelessWidget {
  const _SummaryTab({
    required this.selectedZone,
    required this.highRiskCount,
    required this.mediumRiskCount,
    required this.lowRiskCount,
  });

  final CrimeZone? selectedZone;
  final int highRiskCount;
  final int mediumRiskCount;
  final int lowRiskCount;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.only(bottom: 8),
      children: [
        if (selectedZone != null)
          _ZoneSpotlight(zone: selectedZone!)
        else
          const _EmptyDeckState(
            title: 'Selecciona una zona',
            message: 'Toca un marcador o usa el filtro para ver el detalle.',
          ),
        const SizedBox(height: 12),
        RiskLegend(
          highCount: highRiskCount,
          mediumCount: mediumRiskCount,
          lowCount: lowRiskCount,
        ),
        const SizedBox(height: 12),
        _InsightCard(
          icon: AppConfig.hasGoogleMapsApiKey
              ? Icons.check_circle_rounded
              : Icons.map_outlined,
          title: AppConfig.hasGoogleMapsApiKey
              ? 'Base lista para mapa real'
              : 'Mapa demo listo',
          body: AppConfig.hasGoogleMapsApiKey
              ? 'La clave ya existe. Falta conectar capas y reportes reales.'
              : 'La estructura visual ya esta preparada para enchufar Google Maps.',
        ),
      ],
    );
  }
}

class _ZoneSpotlight extends StatelessWidget {
  const _ZoneSpotlight({required this.zone});

  final CrimeZone zone;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surfaceSoft,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      zone.title,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      zone.district,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
              _RiskPill(level: zone.riskLevel),
            ],
          ),
          const SizedBox(height: 14),
          Text(zone.summary, style: Theme.of(context).textTheme.bodyLarge),
          const SizedBox(height: 14),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _FactChip(
                icon: Icons.warning_amber_rounded,
                label: '${zone.activeReports} reportes',
              ),
              _FactChip(
                icon: Icons.shield_outlined,
                label: '${zone.resolutionRate}% resueltos',
              ),
              _FactChip(
                icon: Icons.trending_up_rounded,
                label: zone.trendLabel,
              ),
              _FactChip(
                icon: Icons.place_outlined,
                label:
                    '${zone.latitude.toStringAsFixed(4)}, ${zone.longitude.toStringAsFixed(4)}',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RiskPill extends StatelessWidget {
  const _RiskPill({required this.level});

  final RiskLevel level;

  @override
  Widget build(BuildContext context) {
    final color = switch (level) {
      RiskLevel.low => AppColors.success,
      RiskLevel.medium => AppColors.warning,
      RiskLevel.high => AppColors.danger,
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        'Riesgo ${level.label.toLowerCase()}',
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: AppColors.textPrimary,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _FactChip extends StatelessWidget {
  const _FactChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: AppColors.primaryDark),
          const SizedBox(width: 8),
          Text(label, style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }
}

class _InsightCard extends StatelessWidget {
  const _InsightCard({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surfaceSoft,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.outline),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: AppColors.primaryDark),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 4),
                Text(body, style: Theme.of(context).textTheme.bodyMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ZonesTab extends StatelessWidget {
  const _ZonesTab({
    required this.visibleZones,
    required this.selectedZone,
    required this.onZoneSelected,
  });

  final List<CrimeZone> visibleZones;
  final CrimeZone? selectedZone;
  final ValueChanged<String> onZoneSelected;

  @override
  Widget build(BuildContext context) {
    if (visibleZones.isEmpty) {
      return const _EmptyDeckState(
        title: 'Sin resultados',
        message: 'Prueba otra busqueda o cambia el filtro.',
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.only(bottom: 8),
      itemCount: visibleZones.length + 1,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        if (index == 0) {
          return const _InsightCard(
            icon: Icons.swipe_vertical_rounded,
            title: 'Lista rapida',
            body: 'Toca una tarjeta para ver su detalle en el mapa.',
          );
        }

        final zone = visibleZones[index - 1];
        return CrimeZoneCard(
          zone: zone,
          compact: true,
          isSelected: selectedZone?.id == zone.id,
          onTap: () => onZoneSelected(zone.id),
        );
      },
    );
  }
}

class _PlanTab extends StatelessWidget {
  const _PlanTab();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.only(bottom: 8),
      children: const [
        _InsightCard(
          icon: Icons.route_rounded,
          title: 'Siguiente foco',
          body:
              'Mantener la home corta, clara y centrada en exploracion por mapa.',
        ),
        SizedBox(height: 12),
        _PlanStep(
          step: '1',
          title: 'Conectar datos',
          body: 'Reemplazar mock por una API o backend con zonas y reportes.',
        ),
        SizedBox(height: 10),
        _PlanStep(
          step: '2',
          title: 'Montar Google Maps',
          body: 'Usar mapa real, marcadores y capas por nivel de riesgo.',
        ),
        SizedBox(height: 10),
        _PlanStep(
          step: '3',
          title: 'Simplificar flujo',
          body: 'Priorizar acciones clave para que nadie se pierda en la app.',
        ),
      ],
    );
  }
}

class _PlanStep extends StatelessWidget {
  const _PlanStep({
    required this.step,
    required this.title,
    required this.body,
  });

  final String step;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surfaceSoft,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.outline),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(step, style: Theme.of(context).textTheme.titleMedium),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 4),
                Text(body, style: Theme.of(context).textTheme.bodyMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyDeckState extends StatelessWidget {
  const _EmptyDeckState({required this.title, required this.message});

  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return SafePlaceSurfaceCard(
      radius: 22,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 6),
          Text(message, style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }
}
