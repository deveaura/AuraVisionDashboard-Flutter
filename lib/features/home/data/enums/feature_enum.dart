import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';

enum Feature {
  cameras(
    name: AppStrings.cameras,
    icon: Icons.videocam,
    selectedIcon: Icons.videocam_outlined,
  ),
  campusAreas(
    name: AppStrings.campusAreas,
    icon: Icons.place,
    selectedIcon: Icons.place_outlined,
  ),
  violations(
    name: AppStrings.violations,
    icon: Icons.warning,
    selectedIcon: Icons.warning_amber_outlined,
  ),
  users(
    name: AppStrings.users,
    icon: Icons.person,
    selectedIcon: Icons.person_outlined,
  ),
  logs(
    name: AppStrings.activityLogs,
    icon: Icons.receipt,
    selectedIcon: Icons.receipt_outlined,
  ),
  statistics(
    name: AppStrings.statistics,
    icon: Icons.insert_chart,
    selectedIcon: Icons.insert_chart_outlined,
  );

  final String name;
  final IconData icon;
  final IconData selectedIcon;
  const Feature({
    required this.name,
    required this.icon,
    required this.selectedIcon,
  });
}
