part of '../statistics_model.dart';

class TopViolationType {
  final int violationTypeId;
  final int count;

  TopViolationType({required this.violationTypeId, required this.count});

  TopViolationType copyWith({int? violationTypeId, int? count}) =>
      TopViolationType(
        violationTypeId: violationTypeId ?? this.violationTypeId,
        count: count ?? this.count,
      );

  factory TopViolationType.fromJson(String str) =>
      TopViolationType.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory TopViolationType.fromMap(Map<String, dynamic> json) =>
      TopViolationType(
        violationTypeId: json["violation_type_id"],
        count: json["count"],
      );

  Map<String, dynamic> toMap() => {
    "violation_type_id": violationTypeId,
    "count": count,
  };
}
