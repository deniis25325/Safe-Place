import 'package:flutter/material.dart';
import 'package:safe_place/core/config/app_config.dart';
import 'package:safe_place/features/home/domain/models/crime_zone.dart';
import 'package:safe_place/features/home/domain/models/user_map_location.dart';
import 'package:safe_place/features/home/presentation/widgets/map/crime_map_scene.dart';
import 'package:safe_place/features/home/presentation/widgets/map/google_crime_map_scene.dart';
import 'package:safe_place/features/home/presentation/widgets/map/map_overlay_chip.dart';
import 'package:safe_place/shared/widgets/safe_place_surface_card.dart';

class CrimeMapPanel extends StatelessWidget {
  const CrimeMapPanel({
    super.key,
    required this.zones,
    required this.selectedZone,
    required this.userLocation,
    required this.locationFocusRequest,
    required this.onZoneSelected,
    required this.onLocateUserPressed,
    this.height,
  });

  final List<CrimeZone> zones;
  final CrimeZone? selectedZone;
  final UserMapLocation? userLocation;
  final int locationFocusRequest;
  final ValueChanged<String> onZoneSelected;
  final VoidCallback onLocateUserPressed;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final panel = SafePlaceSurfaceCard(
      padding: const EdgeInsets.all(16),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final hasBoundedHeight = constraints.maxHeight.isFinite;
          final sceneHeight = hasBoundedHeight
              ? (constraints.maxHeight - 48).clamp(180.0, constraints.maxHeight)
              : 320.0;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Mapa de zonas',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  MapOverlayChip(
                    icon: Icons.layers_rounded,
                    label: AppConfig.hasGoogleMapsApiKey
                        ? 'Google Maps'
                        : 'Demo',
                  ),
                ],
              ),
              const SizedBox(height: 14),
              if (hasBoundedHeight)
                Expanded(child: _buildScene())
              else
                SizedBox(height: sceneHeight, child: _buildScene()),
            ],
          );
        },
      ),
    );

    if (height == null) {
      return panel;
    }

    return SizedBox(height: height, child: panel);
  }

  Widget _buildScene() {
    if (AppConfig.hasGoogleMapsApiKey) {
      return GoogleCrimeMapScene(
        zones: zones,
        selectedZone: selectedZone,
        userLocation: userLocation,
        locationFocusRequest: locationFocusRequest,
        onZoneSelected: onZoneSelected,
        onLocateUserPressed: onLocateUserPressed,
      );
    }

    return CrimeMapScene(
      zones: zones,
      selectedZone: selectedZone,
      onLocateUserPressed: onLocateUserPressed,
      onZoneSelected: onZoneSelected,
    );
  }
}
