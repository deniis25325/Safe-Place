import 'package:flutter/material.dart';
import 'package:safe_place/app/app_view.dart';
import 'package:safe_place/core/theme/app_theme.dart';
import 'package:safe_place/features/alerts/data/local_zone_notification_service.dart';
import 'package:safe_place/features/alerts/presentation/controllers/alert_settings_controller.dart';
import 'package:safe_place/features/auth/data/mock_auth_repository.dart';
import 'package:safe_place/features/auth/presentation/controllers/auth_controller.dart';
import 'package:safe_place/features/home/data/mock_crime_repository.dart';
import 'package:safe_place/features/home/presentation/controllers/home_controller.dart';
import 'package:safe_place/features/reports/presentation/controllers/report_controller.dart';

class SafePlaceApp extends StatefulWidget {
  const SafePlaceApp({super.key});

  @override
  State<SafePlaceApp> createState() => _SafePlaceAppState();
}

class _SafePlaceAppState extends State<SafePlaceApp> {
  late final AuthController _authController;
  late final AlertSettingsController _alertSettingsController;
  late final HomeController _homeController;
  late final ReportController _reportController;

  @override
  void initState() {
    super.initState();
    _authController = AuthController(MockAuthRepository());
    _alertSettingsController = AlertSettingsController();
    _homeController = HomeController(
      MockCrimeRepository(),
      LocalZoneNotificationService(),
    );
    _reportController = ReportController();
  }

  @override
  void dispose() {
    _authController.dispose();
    _alertSettingsController.dispose();
    _homeController.dispose();
    _reportController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Safe Place',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      home: AppView(
        authController: _authController,
        alertSettingsController: _alertSettingsController,
        homeController: _homeController,
        reportController: _reportController,
      ),
    );
  }
}
