import 'package:flutter/material.dart';
import 'package:safe_place/core/theme/app_colors.dart';
import 'package:safe_place/features/home/domain/models/crime_zone.dart';

class ZoneMapPainter extends CustomPainter {
  ZoneMapPainter({required this.zones, required this.selectedZoneId});

  final List<CrimeZone> zones;
  final String? selectedZoneId;

  @override
  void paint(Canvas canvas, Size size) {
    _paintBase(canvas, size);
    _paintRoadGrid(canvas, size);
    _paintDistricts(canvas, size);
  }

  void _paintBase(Canvas canvas, Size size) {
    final bounds = Offset.zero & size;

    canvas.drawRect(
      bounds,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.mapGradientStart, AppColors.mapGradientEnd],
        ).createShader(bounds),
    );

    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.width * 0.86, size.height * 0.18),
        width: size.width * 0.32,
        height: size.height * 0.20,
      ),
      Paint()..color = AppColors.white.withValues(alpha: 0.18),
    );

    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.width * 0.14, size.height * 0.88),
        width: size.width * 0.34,
        height: size.height * 0.24,
      ),
      Paint()..color = AppColors.white.withValues(alpha: 0.16),
    );
  }

  void _paintDistricts(Canvas canvas, Size size) {
    for (var index = 0; index < zones.length; index++) {
      final zone = zones[index];
      final center = Offset(zone.mapX * size.width, zone.mapY * size.height);
      final path = _buildDistrictPath(center, size, index);
      final isSelected = zone.id == selectedZoneId;
      final color = _riskColor(zone.riskLevel);

      canvas.drawPath(
        path,
        Paint()..color = color.withValues(alpha: isSelected ? 0.72 : 0.54),
      );
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = isSelected ? 3.2 : 2
          ..color = isSelected
              ? AppColors.primaryDark.withValues(alpha: 0.82)
              : AppColors.white.withValues(alpha: 0.92),
      );
    }
  }

  void _paintRoadGrid(Canvas canvas, Size size) {
    final casingPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = AppColors.white.withValues(alpha: 0.9);

    final roadPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = AppColors.primaryDark.withValues(alpha: 0.15);

    for (final path in _roadPaths(size)) {
      canvas.drawPath(path, casingPaint);
      canvas.drawPath(path, roadPaint);
    }
  }

  List<Path> _roadPaths(Size size) {
    return [
      Path()
        ..moveTo(size.width * 0.08, size.height * 0.32)
        ..cubicTo(
          size.width * 0.24,
          size.height * 0.26,
          size.width * 0.42,
          size.height * 0.12,
          size.width * 0.90,
          size.height * 0.24,
        ),
      Path()
        ..moveTo(size.width * 0.10, size.height * 0.72)
        ..cubicTo(
          size.width * 0.32,
          size.height * 0.50,
          size.width * 0.56,
          size.height * 0.82,
          size.width * 0.92,
          size.height * 0.64,
        ),
      Path()
        ..moveTo(size.width * 0.34, size.height * 0.10)
        ..cubicTo(
          size.width * 0.44,
          size.height * 0.30,
          size.width * 0.58,
          size.height * 0.56,
          size.width * 0.62,
          size.height * 0.92,
        ),
    ];
  }

  Path _buildDistrictPath(Offset center, Size size, int index) {
    final radiusX = size.width * (0.11 + (index.isEven ? 0.018 : 0.0));
    final radiusY = size.height * (0.11 + ((index % 3) * 0.012));

    final points = [
      Offset(center.dx - radiusX * 0.95, center.dy - radiusY * 0.12),
      Offset(center.dx - radiusX * 0.45, center.dy - radiusY * 0.94),
      Offset(center.dx + radiusX * 0.58, center.dy - radiusY * 0.84),
      Offset(center.dx + radiusX * 1.02, center.dy - radiusY * 0.04),
      Offset(center.dx + radiusX * 0.68, center.dy + radiusY * 0.98),
      Offset(center.dx - radiusX * 0.26, center.dy + radiusY * 0.90),
      Offset(center.dx - radiusX * 1.02, center.dy + radiusY * 0.48),
    ];

    return Path()
      ..moveTo(points.first.dx, points.first.dy)
      ..lineTo(points[1].dx, points[1].dy)
      ..lineTo(points[2].dx, points[2].dy)
      ..lineTo(points[3].dx, points[3].dy)
      ..lineTo(points[4].dx, points[4].dy)
      ..lineTo(points[5].dx, points[5].dy)
      ..lineTo(points[6].dx, points[6].dy)
      ..close();
  }

  Color _riskColor(RiskLevel level) {
    return switch (level) {
      RiskLevel.low => AppColors.success,
      RiskLevel.medium => AppColors.warning,
      RiskLevel.high => AppColors.danger,
    };
  }

  @override
  bool shouldRepaint(covariant ZoneMapPainter oldDelegate) {
    return oldDelegate.zones != zones ||
        oldDelegate.selectedZoneId != selectedZoneId;
  }
}
