part of '../statistics_model.dart';

class ViolationsStatusPercentage {
  final String violationStatus;
  final double percentage;

  ViolationsStatusPercentage({
    required this.violationStatus,
    required this.percentage,
  });

  ViolationsStatusPercentage copyWith({
    String? violationStatus,
    double? percentage,
  }) => ViolationsStatusPercentage(
    violationStatus: violationStatus ?? this.violationStatus,
    percentage: percentage ?? this.percentage,
  );

  factory ViolationsStatusPercentage.fromJson(String str) =>
      ViolationsStatusPercentage.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory ViolationsStatusPercentage.fromMap(Map<String, dynamic> json) =>
      ViolationsStatusPercentage(
        violationStatus: json["violation_status"],
        percentage: json["percentage"]?.toDouble(),
      );

  Map<String, dynamic> toMap() => {
    "violation_status": violationStatus,
    "percentage": percentage,
  };
}
