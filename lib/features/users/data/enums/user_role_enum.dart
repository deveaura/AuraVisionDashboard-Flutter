import '../../../../core/constants/app_strings.dart';

enum UserRole {
  superAdmin(id: 1, name: "SuperAdmin", displayName: AppStrings.superAdmin),
  admin(id: 2, name: "Admin", displayName: AppStrings.admin),
  security(id: 3, name: "SecurityAgent", displayName: AppStrings.securityAgent);

  final int id;
  final String name, displayName;

  const UserRole({
    required this.id,
    required this.name,
    required this.displayName,
  });
}
