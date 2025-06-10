part of '../statistics_model.dart';

class CountsByPeriod {
  final int today;
  final int week;
  final int month;

  CountsByPeriod({
    required this.today,
    required this.week,
    required this.month,
  });

  CountsByPeriod copyWith({int? today, int? week, int? month}) =>
      CountsByPeriod(
        today: today ?? this.today,
        week: week ?? this.week,
        month: month ?? this.month,
      );

  factory CountsByPeriod.fromJson(String str) =>
      CountsByPeriod.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory CountsByPeriod.fromMap(Map<String, dynamic> json) => CountsByPeriod(
    today: json["today"],
    week: json["week"],
    month: json["month"],
  );

  Map<String, dynamic> toMap() => {
    "today": today,
    "week": week,
    "month": month,
  };
}
