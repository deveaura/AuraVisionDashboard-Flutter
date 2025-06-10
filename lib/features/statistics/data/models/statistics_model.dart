import 'dart:convert';

part 'user_statistics/user_statistics_model.dart';
part 'user_statistics/admins_per_campus.dart';
part 'user_statistics/total_enabled_users_per_role.dart';
part 'user_statistics/security_agents_per_campus.dart';

part 'violation_statistics/violation_statistics_model.dart';
part 'violation_statistics/counts_by_period.dart';
part 'violation_statistics/frequency_per_month.dart';
part 'violation_statistics/top_violation_type.dart';
part 'violation_statistics/total_by_detection_method.dart';
part 'violation_statistics/violation_per_campus.dart';
part 'violation_statistics/violations_status_percentage.dart';

class StatisticsModel {
  final UserStatisticsModel userStatistics;
  final ViolationStatisticsModel violationStatistics;

  StatisticsModel({
    required this.userStatistics,
    required this.violationStatistics,
  });

  StatisticsModel copyWith({
    UserStatisticsModel? userStatistics,
    ViolationStatisticsModel? violationStatistics,
  }) => StatisticsModel(
    userStatistics: userStatistics ?? this.userStatistics,
    violationStatistics: violationStatistics ?? this.violationStatistics,
  );

  factory StatisticsModel.fromJson(String str) =>
      StatisticsModel.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory StatisticsModel.fromMap(Map<String, dynamic> json) => StatisticsModel(
    userStatistics: UserStatisticsModel.fromMap(json["user_statistics"]),
    violationStatistics: ViolationStatisticsModel.fromMap(
      json["violation_statistics"],
    ),
  );

  Map<String, dynamic> toMap() => {
    "user_statistics": userStatistics.toMap(),
    "violation_statistics": violationStatistics.toMap(),
  };
}

class CampusArea {
  final int id;
  final String name;

  CampusArea({required this.id, required this.name});

  CampusArea copyWith({int? id, String? name}) =>
      CampusArea(id: id ?? this.id, name: name ?? this.name);

  factory CampusArea.fromJson(String str) =>
      CampusArea.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory CampusArea.fromMap(Map<String, dynamic> json) =>
      CampusArea(id: json["id"], name: json["name"]);

  Map<String, dynamic> toMap() => {"id": id, "name": name};
}

class CampusUserCount {
  final CampusArea campusArea;
  final int count;

  CampusUserCount({required this.campusArea, required this.count});
}
