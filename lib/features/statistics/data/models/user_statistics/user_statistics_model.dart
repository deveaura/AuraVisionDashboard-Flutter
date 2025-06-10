part of '../statistics_model.dart';

class UserStatisticsModel {
  final int loggedInUsersCount;
  final List<TotalEnabledUsersPerRole> totalEnabledUsersPerRole;
  final List<SecurityAgentsPerCampus> securityAgentsPerCampus;
  final List<AdminsPerCampus> adminsPerCampus;

  UserStatisticsModel({
    required this.loggedInUsersCount,
    required this.totalEnabledUsersPerRole,
    required this.securityAgentsPerCampus,
    required this.adminsPerCampus,
  });

  UserStatisticsModel copyWith({
    int? loggedInUsersCount,
    List<TotalEnabledUsersPerRole>? totalEnabledUsersPerRole,
    List<SecurityAgentsPerCampus>? securityAgentsPerCampus,
    List<AdminsPerCampus>? adminsPerCampus,
  }) => UserStatisticsModel(
    loggedInUsersCount: loggedInUsersCount ?? this.loggedInUsersCount,
    totalEnabledUsersPerRole:
        totalEnabledUsersPerRole ?? this.totalEnabledUsersPerRole,
    securityAgentsPerCampus:
        securityAgentsPerCampus ?? this.securityAgentsPerCampus,
    adminsPerCampus: adminsPerCampus ?? this.adminsPerCampus,
  );

  factory UserStatisticsModel.fromJson(String str) =>
      UserStatisticsModel.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory UserStatisticsModel.fromMap(Map<String, dynamic> json) =>
      UserStatisticsModel(
        loggedInUsersCount: json["logged_in_users_count"],
        totalEnabledUsersPerRole: List<TotalEnabledUsersPerRole>.from(
          json["total_enabled_users_per_role"].map(
            (x) => TotalEnabledUsersPerRole.fromMap(x),
          ),
        ),
        securityAgentsPerCampus: List<SecurityAgentsPerCampus>.from(
          json["security_agents_per_campus"].map(
            (x) => SecurityAgentsPerCampus.fromMap(x),
          ),
        ),
        adminsPerCampus: List<AdminsPerCampus>.from(
          json["admins_per_campus"].map((x) => AdminsPerCampus.fromMap(x)),
        ),
      );

  Map<String, dynamic> toMap() => {
    "logged_in_users_count": loggedInUsersCount,
    "total_enabled_users_per_role": List<dynamic>.from(
      totalEnabledUsersPerRole.map((x) => x.toMap()),
    ),
    "security_agents_per_campus": List<dynamic>.from(
      securityAgentsPerCampus.map((x) => x.toMap()),
    ),
    "admins_per_campus": List<dynamic>.from(
      adminsPerCampus.map((x) => x.toMap()),
    ),
  };
}
