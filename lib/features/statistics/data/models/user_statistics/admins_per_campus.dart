part of '../statistics_model.dart';

class AdminsPerCampus {
  final CampusArea campusArea;
  final int adminsCount;

  AdminsPerCampus({required this.campusArea, required this.adminsCount});

  AdminsPerCampus copyWith({CampusArea? campusArea, int? adminsCount}) =>
      AdminsPerCampus(
        campusArea: campusArea ?? this.campusArea,
        adminsCount: adminsCount ?? this.adminsCount,
      );

  factory AdminsPerCampus.fromJson(String str) =>
      AdminsPerCampus.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory AdminsPerCampus.fromMap(Map<String, dynamic> json) => AdminsPerCampus(
    campusArea: CampusArea.fromMap(json["campus_area"]),
    adminsCount: json["admins_count"],
  );

  Map<String, dynamic> toMap() => {
    "campus_area": campusArea.toMap(),
    "admins_count": adminsCount,
  };
}
