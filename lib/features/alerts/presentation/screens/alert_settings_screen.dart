import 'package:flutter/material.dart';
import 'package:safe_place/core/theme/app_colors.dart';
import 'package:safe_place/features/alerts/presentation/controllers/alert_settings_controller.dart';
import 'package:safe_place/shared/widgets/safe_place_surface_card.dart';

class AlertSettingsScreen extends StatelessWidget {
  const AlertSettingsScreen({super.key, required this.alertSettingsController});

  final AlertSettingsController alertSettingsController;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.homeBackgroundTop,
              AppColors.homeBackgroundBottom,
            ],
          ),
        ),
        child: SafeArea(
          child: AnimatedBuilder(
            animation: alertSettingsController,
            builder: (context, _) {
              final settings = alertSettingsController.settings;

              return ListView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                children: [
                  Row(
                    children: [
                      IconButton(
                        tooltip: 'Volver',
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.arrow_back_rounded),
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          'Alertas por zona',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SafePlaceSurfaceCard(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _SettingsSwitch(
                          title: 'Activar alertas',
                          subtitle:
                              'Recibe avisos cuando detectemos una zona cercana.',
                          value: settings.enabled,
                          onChanged: alertSettingsController.toggleEnabled,
                        ),
                        const SizedBox(height: 8),
                        _SettingsSwitch(
                          title: 'Segundo plano',
                          subtitle:
                              'Reservado para la siguiente fase con monitoreo continuo.',
                          value: settings.backgroundMonitoringEnabled,
                          onChanged: alertSettingsController
                              .toggleBackgroundMonitoring,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  SafePlaceSurfaceCard(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Niveles de riesgo',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 12),
                        _SettingsSwitch(
                          title: 'Alto',
                          subtitle: 'Avisar siempre en zonas rojas.',
                          value: settings.alertHighRisk,
                          onChanged: alertSettingsController.toggleHighRisk,
                        ),
                        _SettingsSwitch(
                          title: 'Medio',
                          subtitle: 'Avisar en zonas amarillas.',
                          value: settings.alertMediumRisk,
                          onChanged: alertSettingsController.toggleMediumRisk,
                        ),
                        _SettingsSwitch(
                          title: 'Bajo',
                          subtitle: 'Opcional para zonas verdes.',
                          value: settings.alertLowRisk,
                          onChanged: alertSettingsController.toggleLowRisk,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  SafePlaceSurfaceCard(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Radio de alerta',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${settings.radiusMeters.round()} metros',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        Slider(
                          min: 300,
                          max: 3000,
                          divisions: 9,
                          value: settings.radiusMeters,
                          onChanged: alertSettingsController.updateRadius,
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _SettingsSwitch extends StatelessWidget {
  const _SettingsSwitch({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return SwitchListTile.adaptive(
      contentPadding: EdgeInsets.zero,
      title: Text(title, style: Theme.of(context).textTheme.titleMedium),
      subtitle: Text(subtitle, style: Theme.of(context).textTheme.bodyMedium),
      activeThumbColor: AppColors.primaryDark,
      value: value,
      onChanged: onChanged,
    );
  }
}
