import 'package:flutter/material.dart';
import 'package:safe_place/core/theme/app_colors.dart';
import 'package:safe_place/features/alerts/presentation/controllers/alert_settings_controller.dart';
import 'package:safe_place/features/auth/presentation/controllers/auth_controller.dart';
import 'package:safe_place/features/home/presentation/controllers/home_controller.dart';
import 'package:safe_place/features/home/presentation/widgets/crime_map_panel.dart';
import 'package:safe_place/features/home/presentation/widgets/home/home_information_deck.dart';
import 'package:safe_place/features/home/presentation/widgets/home/home_overview_strip.dart';
import 'package:safe_place/features/home/presentation/widgets/home/home_search_filter_bar.dart';
import 'package:safe_place/features/home/presentation/widgets/home/home_top_bar.dart';
import 'package:safe_place/features/reports/presentation/controllers/report_controller.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.authController,
    required this.alertSettingsController,
    required this.homeController,
    required this.reportController,
    required this.currentUserName,
  });

  final AuthController authController;
  final AlertSettingsController alertSettingsController;
  final HomeController homeController;
  final ReportController reportController;
  final String currentUserName;

  @override
  Widget build(BuildContext context) {
    final mergedListenable = Listenable.merge([authController, homeController]);

    return Scaffold(
      resizeToAvoidBottomInset: false,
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
            animation: mergedListenable,
            builder: (context, _) {
              final visibleZones = homeController.visibleZones;
              final selectedZone = homeController.selectedZone;

              return LayoutBuilder(
                builder: (context, constraints) {
                  final isWide = constraints.maxWidth >= 960;
                  final contentMaxWidth = isWide ? 1120.0 : 720.0;
                  final horizontalPadding = constraints.maxWidth < 430
                      ? 14.0
                      : 20.0;
                  final mapHeight = isWide
                      ? 0.0
                      : (constraints.maxHeight * 0.40).clamp(300.0, 440.0);

                  return Center(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: contentMaxWidth),
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(
                          horizontalPadding,
                          12,
                          horizontalPadding,
                          horizontalPadding,
                        ),
                        child: Column(
                          children: [
                            HomeTopBar(
                              authController: authController,
                              alertSettingsController: alertSettingsController,
                              reportController: reportController,
                              currentUserName: currentUserName,
                              selectedZone: selectedZone,
                              isLocatingUser: homeController.isLocatingUser,
                              onLocateUser: () =>
                                  _locateUserOnMap(context, homeController),
                              onSyncBackgroundMonitoring: () =>
                                  _syncBackgroundMonitoring(
                                    context,
                                    homeController,
                                  ),
                            ),
                            const SizedBox(height: 12),
                            HomeOverviewStrip(
                              currentUserName: currentUserName,
                              highRiskCount: homeController.highRiskCount,
                              mediumRiskCount: homeController.mediumRiskCount,
                              lowRiskCount: homeController.lowRiskCount,
                            ),
                            const SizedBox(height: 12),
                            HomeSearchFilterBar(
                              selectedFilter: homeController.selectedFilter,
                              onFilterSelected: homeController.setFilter,
                              onSearchChanged: homeController.updateSearchQuery,
                              resultCount: visibleZones.length,
                            ),
                            const SizedBox(height: 12),
                            Expanded(
                              child: isWide
                                  ? Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        Expanded(
                                          flex: 7,
                                          child: CrimeMapPanel(
                                            zones: visibleZones,
                                            selectedZone: selectedZone,
                                            userLocation:
                                                homeController.userLocation,
                                            locationFocusRequest: homeController
                                                .locationFocusRequest,
                                            onZoneSelected:
                                                homeController.selectZone,
                                            onLocateUserPressed: () =>
                                                _locateUserOnMap(
                                                  context,
                                                  homeController,
                                                ),
                                          ),
                                        ),
                                        const SizedBox(width: 16),
                                        SizedBox(
                                          width: 360,
                                          child: HomeInformationDeck(
                                            visibleZones: visibleZones,
                                            selectedZone: selectedZone,
                                            onZoneSelected:
                                                homeController.selectZone,
                                            highRiskCount:
                                                homeController.highRiskCount,
                                            mediumRiskCount:
                                                homeController.mediumRiskCount,
                                            lowRiskCount:
                                                homeController.lowRiskCount,
                                          ),
                                        ),
                                      ],
                                    )
                                  : Column(
                                      children: [
                                        CrimeMapPanel(
                                          zones: visibleZones,
                                          selectedZone: selectedZone,
                                          userLocation:
                                              homeController.userLocation,
                                          locationFocusRequest: homeController
                                              .locationFocusRequest,
                                          onZoneSelected:
                                              homeController.selectZone,
                                          onLocateUserPressed: () =>
                                              _locateUserOnMap(
                                                context,
                                                homeController,
                                              ),
                                          height: mapHeight,
                                        ),
                                        const SizedBox(height: 12),
                                        Expanded(
                                          child: HomeInformationDeck(
                                            visibleZones: visibleZones,
                                            selectedZone: selectedZone,
                                            onZoneSelected:
                                                homeController.selectZone,
                                            highRiskCount:
                                                homeController.highRiskCount,
                                            mediumRiskCount:
                                                homeController.mediumRiskCount,
                                            lowRiskCount:
                                                homeController.lowRiskCount,
                                          ),
                                        ),
                                      ],
                                    ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }

  Future<void> _locateUserOnMap(
    BuildContext context,
    HomeController homeController,
  ) async {
    final message = await homeController.focusOnUserLocation();
    if (message == null || !context.mounted) {
      final zoneAlertMessage = homeController.buildZoneAlertMessage(
        alertSettingsController.settings,
      );
      if (zoneAlertMessage == null || !context.mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(zoneAlertMessage),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 3),
        ),
      );

      await _syncBackgroundMonitoring(context, homeController);
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _syncBackgroundMonitoring(
    BuildContext context,
    HomeController homeController,
  ) async {
    final message = await homeController.syncBackgroundMonitoring(
      alertSettingsController.settings,
    );
    if (message == null || !context.mounted) {
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
      ),
    );
  }
}
