part of '../statistics_model.dart';

class FrequencyPerMonth {
  final String month;
  final int violationsCount;

  FrequencyPerMonth({required this.month, required this.violationsCount});

  FrequencyPerMonth copyWith({String? month, int? violationsCount}) =>
      FrequencyPerMonth(
        month: month ?? this.month,
        violationsCount: violationsCount ?? this.violationsCount,
      );

  factory FrequencyPerMonth.fromJson(String str) =>
      FrequencyPerMonth.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory FrequencyPerMonth.fromMap(Map<String, dynamic> json) =>
      FrequencyPerMonth(
        month: json["month"],
        violationsCount: json["violations_count"],
      );

  Map<String, dynamic> toMap() => {
    "month": month,
    "violations_count": violationsCount,
  };
}
