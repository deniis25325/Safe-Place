import 'package:flutter/material.dart';
import 'package:safe_place/core/theme/app_colors.dart';

class MapActionMenu extends StatefulWidget {
  const MapActionMenu({super.key, required this.onCenterMap});

  final VoidCallback onCenterMap;

  @override
  State<MapActionMenu> createState() => _MapActionMenuState();
}

class _MapActionMenuState extends State<MapActionMenu> {
  bool _isOpen = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        _GlassIconButton(
          icon: _isOpen ? Icons.close_rounded : Icons.more_horiz_rounded,
          tooltip: 'Opciones del mapa',
          onPressed: () => setState(() => _isOpen = !_isOpen),
        ),
        const SizedBox(height: 10),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 180),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          child: _isOpen
              ? _ActionsPanel(onCenterMap: widget.onCenterMap)
              : const SizedBox.shrink(),
        ),
      ],
    );
  }
}

class MapCenterButton extends StatelessWidget {
  const MapCenterButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return _GlassIconButton(
      icon: Icons.my_location_rounded,
      tooltip: 'Centrar mapa',
      onPressed: onPressed,
    );
  }
}

class _ActionsPanel extends StatelessWidget {
  const _ActionsPanel({required this.onCenterMap});

  final VoidCallback onCenterMap;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 196,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.90),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.white.withValues(alpha: 0.92)),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryDark.withValues(alpha: 0.08),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _MapActionTile(
            icon: Icons.my_location_rounded,
            label: 'Centrar mapa',
            onTap: onCenterMap,
          ),
          _MapActionTile(
            icon: Icons.report_rounded,
            label: 'Crear denuncia',
            onTap: () => _showComingSoon(context, 'Denuncias'),
          ),
          _MapActionTile(
            icon: Icons.local_police_rounded,
            label: 'Llamar Carabineros',
            onTap: () => _showComingSoon(context, 'Emergencias'),
          ),
          _MapActionTile(
            icon: Icons.settings_rounded,
            label: 'Configurar alertas',
            onTap: () => _showComingSoon(context, 'Alertas'),
          ),
        ],
      ),
    );
  }

  void _showComingSoon(BuildContext context, String moduleName) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$moduleName quedara conectado en la siguiente fase.'),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }
}

class _MapActionTile extends StatelessWidget {
  const _MapActionTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
        child: Row(
          children: [
            Icon(icon, size: 20, color: AppColors.primaryDark),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GlassIconButton extends StatelessWidget {
  const _GlassIconButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.90),
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.white.withValues(alpha: 0.92)),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryDark.withValues(alpha: 0.08),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: IconButton(
        tooltip: tooltip,
        onPressed: onPressed,
        icon: Icon(icon, color: AppColors.primaryDark),
      ),
    );
  }
}
