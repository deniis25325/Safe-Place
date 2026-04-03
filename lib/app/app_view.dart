import 'package:flutter/material.dart';
import 'package:safe_place/features/alerts/presentation/controllers/alert_settings_controller.dart';
import 'package:safe_place/features/auth/presentation/controllers/auth_controller.dart';
import 'package:safe_place/features/home/presentation/controllers/home_controller.dart';
import 'package:safe_place/features/home/presentation/screens/home_screen.dart';
import 'package:safe_place/features/reports/presentation/controllers/report_controller.dart';

class AppView extends StatelessWidget {
  const AppView({
    super.key,
    required this.authController,
    required this.alertSettingsController,
    required this.homeController,
    required this.reportController,
  });

  final AuthController authController;
  final AlertSettingsController alertSettingsController;
  final HomeController homeController;
  final ReportController reportController;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: authController,
      builder: (context, _) {
        return HomeScreen(
          authController: authController,
          alertSettingsController: alertSettingsController,
          homeController: homeController,
          reportController: reportController,
          currentUserName: authController.currentUser?.name ?? 'Invitado',
        );
      },
    );
  }
}
