part of '../statistics_model.dart';

class ViolationsPerCampus {
  final CampusArea campusArea;
  final int violationsCount;

  ViolationsPerCampus({
    required this.campusArea,
    required this.violationsCount,
  });

  ViolationsPerCampus copyWith({
    CampusArea? campusArea,
    int? violationsCount,
  }) => ViolationsPerCampus(
    campusArea: campusArea ?? this.campusArea,
    violationsCount: violationsCount ?? this.violationsCount,
  );

  factory ViolationsPerCampus.fromJson(String str) =>
      ViolationsPerCampus.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory ViolationsPerCampus.fromMap(Map<String, dynamic> json) =>
      ViolationsPerCampus(
        campusArea: CampusArea.fromMap(json["campus_area"]),
        violationsCount: json["violations_count"],
      );

  Map<String, dynamic> toMap() => {
    "campus_area": campusArea.toMap(),
    "violations_count": violationsCount,
  };
}
