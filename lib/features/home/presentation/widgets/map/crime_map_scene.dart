import 'package:flutter/material.dart';
import 'package:safe_place/features/home/domain/models/crime_zone.dart';
import 'package:safe_place/features/home/presentation/widgets/map/map_action_menu.dart';
import 'package:safe_place/features/home/presentation/widgets/map/map_overlay_chip.dart';
import 'package:safe_place/features/home/presentation/widgets/map/selected_zone_preview_card.dart';
import 'package:safe_place/features/home/presentation/widgets/map/zone_map_marker.dart';
import 'package:safe_place/features/home/presentation/widgets/map/zone_map_painter.dart';

class CrimeMapScene extends StatelessWidget {
  const CrimeMapScene({
    super.key,
    required this.zones,
    required this.selectedZone,
    required this.onZoneSelected,
    required this.onLocateUserPressed,
  });

  final List<CrimeZone> zones;
  final CrimeZone? selectedZone;
  final ValueChanged<String> onZoneSelected;
  final VoidCallback onLocateUserPressed;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(30),
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: ZoneMapPainter(
                zones: zones,
                selectedZoneId: selectedZone?.id,
              ),
            ),
          ),
          Positioned(
            top: 14,
            left: 14,
            child: MapOverlayChip(
              icon: Icons.place_rounded,
              label: '${zones.length} zonas',
            ),
          ),
          Positioned(
            right: 14,
            bottom: selectedZone == null ? 14 : 120,
            child: MapCenterButton(onPressed: onLocateUserPressed),
          ),
          LayoutBuilder(
            builder: (context, constraints) {
              return Stack(
                children: [
                  for (final zone in zones)
                    Positioned(
                      left: zone.mapX * constraints.maxWidth - 18,
                      top: zone.mapY * constraints.maxHeight - 32,
                      child: ZoneMapMarker(
                        riskLevel: zone.riskLevel,
                        isSelected: selectedZone?.id == zone.id,
                        onTap: () => onZoneSelected(zone.id),
                      ),
                    ),
                ],
              );
            },
          ),
          if (selectedZone != null)
            Positioned(
              left: 14,
              right: 14,
              bottom: 14,
              child: SelectedZonePreviewCard(zone: selectedZone!),
            ),
        ],
      ),
    );
  }
}
