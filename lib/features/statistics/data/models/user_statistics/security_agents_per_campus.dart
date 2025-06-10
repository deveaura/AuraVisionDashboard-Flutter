part of '../statistics_model.dart';

class SecurityAgentsPerCampus {
  final CampusArea campusArea;
  final int usersCount;

  SecurityAgentsPerCampus({required this.campusArea, required this.usersCount});

  SecurityAgentsPerCampus copyWith({CampusArea? campusArea, int? usersCount}) =>
      SecurityAgentsPerCampus(
        campusArea: campusArea ?? this.campusArea,
        usersCount: usersCount ?? this.usersCount,
      );

  factory SecurityAgentsPerCampus.fromJson(String str) =>
      SecurityAgentsPerCampus.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory SecurityAgentsPerCampus.fromMap(Map<String, dynamic> json) =>
      SecurityAgentsPerCampus(
        campusArea: CampusArea.fromMap(json["campus_area"]),
        usersCount: json["users_count"],
      );

  Map<String, dynamic> toMap() => {
    "campus_area": campusArea.toMap(),
    "users_count": usersCount,
  };
}
