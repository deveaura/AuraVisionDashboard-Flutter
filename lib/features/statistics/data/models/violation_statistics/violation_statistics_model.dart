part of '../statistics_model.dart';

class ViolationStatisticsModel {
  final TotalByDetectionMethod totalByDetectionMethod;
  final List<FrequencyPerMonth> frequencyPerMonth;
  final CountsByPeriod countsByPeriod;
  final List<TopViolationType> topViolationTypes;
  final List<ViolationsPerCampus> violationsPerCampus;
  final List<ViolationsStatusPercentage> violationsStatusPercentage;

  ViolationStatisticsModel({
    required this.totalByDetectionMethod,
    required this.frequencyPerMonth,
    required this.countsByPeriod,
    required this.topViolationTypes,
    required this.violationsPerCampus,
    required this.violationsStatusPercentage,
  });

  ViolationStatisticsModel copyWith({
    TotalByDetectionMethod? totalByDetectionMethod,
    List<FrequencyPerMonth>? frequencyPerMonth,
    CountsByPeriod? countsByPeriod,
    List<TopViolationType>? topViolationTypes,
    List<ViolationsPerCampus>? violationsPerCampus,
    List<ViolationsStatusPercentage>? violationsStatusPercentage,
  }) => ViolationStatisticsModel(
    totalByDetectionMethod:
        totalByDetectionMethod ?? this.totalByDetectionMethod,
    frequencyPerMonth: frequencyPerMonth ?? this.frequencyPerMonth,
    countsByPeriod: countsByPeriod ?? this.countsByPeriod,
    topViolationTypes: topViolationTypes ?? this.topViolationTypes,
    violationsPerCampus: violationsPerCampus ?? this.violationsPerCampus,
    violationsStatusPercentage:
        violationsStatusPercentage ?? this.violationsStatusPercentage,
  );

  factory ViolationStatisticsModel.fromJson(String str) =>
      ViolationStatisticsModel.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory ViolationStatisticsModel.fromMap(Map<String, dynamic> json) =>
      ViolationStatisticsModel(
        totalByDetectionMethod: TotalByDetectionMethod.fromMap(
          json["total_by_detection_method"],
        ),
        frequencyPerMonth: List<FrequencyPerMonth>.from(
          json["frequency_per_month"].map((x) => FrequencyPerMonth.fromMap(x)),
        ),
        countsByPeriod: CountsByPeriod.fromMap(json["counts_by_period"]),
        topViolationTypes: List<TopViolationType>.from(
          json["top_violation_types"].map((x) => TopViolationType.fromMap(x)),
        ),
        violationsPerCampus: List<ViolationsPerCampus>.from(
          json["violations_per_campus"].map(
            (x) => ViolationsPerCampus.fromMap(x),
          ),
        ),
        violationsStatusPercentage: List<ViolationsStatusPercentage>.from(
          json["violations_status_percentage"].map(
            (x) => ViolationsStatusPercentage.fromMap(x),
          ),
        ),
      );

  Map<String, dynamic> toMap() => {
    "total_by_detection_method": totalByDetectionMethod.toMap(),
    "frequency_per_month": List<dynamic>.from(
      frequencyPerMonth.map((x) => x.toMap()),
    ),
    "counts_by_period": countsByPeriod.toMap(),
    "top_violation_types": List<dynamic>.from(
      topViolationTypes.map((x) => x.toMap()),
    ),
    "violations_per_campus": List<dynamic>.from(
      violationsPerCampus.map((x) => x.toMap()),
    ),
    "violations_status_percentage": List<dynamic>.from(
      violationsStatusPercentage.map((x) => x.toMap()),
    ),
  };
}
