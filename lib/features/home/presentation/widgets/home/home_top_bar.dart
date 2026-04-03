import 'package:flutter/material.dart';
import 'package:safe_place/core/theme/app_colors.dart';
import 'package:safe_place/features/alerts/presentation/controllers/alert_settings_controller.dart';
import 'package:safe_place/features/alerts/presentation/screens/alert_settings_screen.dart';
import 'package:safe_place/features/auth/presentation/controllers/auth_controller.dart';
import 'package:safe_place/features/auth/presentation/screens/auth_screen.dart';
import 'package:safe_place/features/home/domain/models/crime_zone.dart';
import 'package:safe_place/features/reports/presentation/controllers/report_controller.dart';
import 'package:safe_place/features/reports/presentation/screens/create_report_screen.dart';
import 'package:safe_place/features/reports/presentation/screens/report_history_screen.dart';
import 'package:safe_place/shared/widgets/safe_place_logo.dart';
import 'package:url_launcher/url_launcher.dart';

class HomeTopBar extends StatelessWidget {
  const HomeTopBar({
    super.key,
    required this.authController,
    required this.alertSettingsController,
    required this.reportController,
    required this.currentUserName,
    required this.selectedZone,
    required this.isLocatingUser,
    required this.onLocateUser,
    required this.onSyncBackgroundMonitoring,
  });

  final AuthController authController;
  final AlertSettingsController alertSettingsController;
  final ReportController reportController;
  final String currentUserName;
  final CrimeZone? selectedZone;
  final bool isLocatingUser;
  final Future<void> Function() onLocateUser;
  final Future<void> Function() onSyncBackgroundMonitoring;

  @override
  Widget build(BuildContext context) {
    final isGuest = authController.currentUser == null;

    return Row(
      children: [
        const Expanded(child: SafePlaceLogo(compact: true)),
        Flexible(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.white.withValues(alpha: 0.70),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.outline),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.location_city_rounded,
                  size: 18,
                  color: AppColors.primaryDark,
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    isGuest ? 'Modo invitado' : 'Hola, $currentUserName',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 8),
        _HomeMoreOptionsButton(
          authController: authController,
          alertSettingsController: alertSettingsController,
          reportController: reportController,
          selectedZone: selectedZone,
          isLocatingUser: isLocatingUser,
          onLocateUser: onLocateUser,
          onSyncBackgroundMonitoring: onSyncBackgroundMonitoring,
        ),
        const SizedBox(width: 6),
        SizedBox(
          width: 44,
          height: 44,
          child: IconButton(
            tooltip: isGuest ? 'Crear cuenta o entrar' : 'Cerrar sesion',
            onPressed: authController.isSubmitting
                ? null
                : () => _handleAccountAction(context, isGuest),
            icon: Icon(
              isGuest ? Icons.account_circle_outlined : Icons.logout_rounded,
              size: 24,
            ),
          ),
        ),
      ],
    );
  }

  void _handleAccountAction(BuildContext context, bool isGuest) {
    if (!isGuest) {
      authController.signOut();
      return;
    }

    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AuthScreen(authController: authController),
      ),
    );
  }
}

enum _HomeMenuAction { locate, report, emergency, alerts, history, settings }

class _HomeMoreOptionsButton extends StatelessWidget {
  const _HomeMoreOptionsButton({
    required this.authController,
    required this.alertSettingsController,
    required this.reportController,
    required this.selectedZone,
    required this.isLocatingUser,
    required this.onLocateUser,
    required this.onSyncBackgroundMonitoring,
  });

  final AuthController authController;
  final AlertSettingsController alertSettingsController;
  final ReportController reportController;
  final CrimeZone? selectedZone;
  final bool isLocatingUser;
  final Future<void> Function() onLocateUser;
  final Future<void> Function() onSyncBackgroundMonitoring;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<_HomeMenuAction>(
      tooltip: 'Mas opciones',
      offset: const Offset(0, 54),
      color: AppColors.white.withValues(alpha: 0.94),
      elevation: 14,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: BorderSide(color: AppColors.outline.withValues(alpha: 0.9)),
      ),
      icon: const Icon(
        Icons.more_horiz_rounded,
        color: AppColors.primaryDark,
        size: 26,
      ),
      onSelected: (action) => _handleMenuAction(context, action),
      itemBuilder: (context) => [
        PopupMenuItem(
          value: _HomeMenuAction.locate,
          child: _MenuRow(
            icon: isLocatingUser
                ? Icons.gps_fixed_rounded
                : Icons.my_location_rounded,
            label: 'Mi ubicacion',
          ),
        ),
        const PopupMenuItem(
          value: _HomeMenuAction.report,
          child: _MenuRow(icon: Icons.report_rounded, label: 'Crear denuncia'),
        ),
        const PopupMenuItem(
          value: _HomeMenuAction.emergency,
          child: _MenuRow(
            icon: Icons.local_police_rounded,
            label: 'Carabineros',
          ),
        ),
        const PopupMenuItem(
          value: _HomeMenuAction.alerts,
          child: _MenuRow(
            icon: Icons.notifications_active_rounded,
            label: 'Alertas por zona',
          ),
        ),
        const PopupMenuItem(
          value: _HomeMenuAction.history,
          child: _MenuRow(icon: Icons.route_rounded, label: 'Historial'),
        ),
        const PopupMenuItem(
          value: _HomeMenuAction.settings,
          child: _MenuRow(icon: Icons.tune_rounded, label: 'Configuracion'),
        ),
      ],
    );
  }

  Future<void> _handleMenuAction(
    BuildContext context,
    _HomeMenuAction action,
  ) async {
    if (action == _HomeMenuAction.locate) {
      await onLocateUser();
      return;
    }

    if (action == _HomeMenuAction.alerts) {
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => AlertSettingsScreen(
            alertSettingsController: alertSettingsController,
          ),
        ),
      );
      await onSyncBackgroundMonitoring();
      return;
    }

    if (action == _HomeMenuAction.emergency) {
      await _callEmergency(context);
      return;
    }

    if (action == _HomeMenuAction.report) {
      final canContinue = await _ensureSignedIn(context);
      if (!canContinue || !context.mounted) {
        return;
      }

      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => CreateReportScreen(
            reportController: reportController,
            reporterName: authController.currentUser!.name,
            selectedZone: selectedZone,
          ),
        ),
      );
      return;
    }

    if (action == _HomeMenuAction.history) {
      final canContinue = await _ensureSignedIn(context);
      if (!canContinue || !context.mounted) {
        return;
      }

      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) =>
              ReportHistoryScreen(reportController: reportController),
        ),
      );
      return;
    }

    final label = switch (action) {
      _HomeMenuAction.report => 'Denuncias',
      _HomeMenuAction.emergency => 'Llamadas de emergencia',
      _HomeMenuAction.alerts => 'Alertas por zona',
      _HomeMenuAction.history => 'Historial',
      _HomeMenuAction.settings => 'Configuracion',
      _HomeMenuAction.locate => 'Mi ubicacion',
    };

    if (!context.mounted) {
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$label quedara conectado en la siguiente fase.'),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<bool> _ensureSignedIn(BuildContext context) async {
    if (authController.currentUser != null) {
      return true;
    }

    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AuthScreen(authController: authController),
      ),
    );

    return authController.currentUser != null;
  }

  Future<void> _callEmergency(BuildContext context) async {
    final didLaunch = await launchUrl(
      Uri(scheme: 'tel', path: '133'),
      mode: LaunchMode.externalApplication,
    );

    if (didLaunch || !context.mounted) {
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'No pudimos abrir la llamada al 133 en este dispositivo.',
        ),
        behavior: SnackBarBehavior.floating,
        duration: Duration(seconds: 2),
      ),
    );
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20, color: AppColors.primaryDark),
        const SizedBox(width: 12),
        Text(
          label,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
