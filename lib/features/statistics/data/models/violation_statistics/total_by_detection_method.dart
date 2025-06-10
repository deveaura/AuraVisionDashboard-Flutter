part of '../statistics_model.dart';

class TotalByDetectionMethod {
  final int detectedByAi;
  final int detectedBySecurity;

  TotalByDetectionMethod({
    required this.detectedByAi,
    required this.detectedBySecurity,
  });

  TotalByDetectionMethod copyWith({
    int? detectedByAi,
    int? detectedBySecurity,
  }) => TotalByDetectionMethod(
    detectedByAi: detectedByAi ?? this.detectedByAi,
    detectedBySecurity: detectedBySecurity ?? this.detectedBySecurity,
  );

  factory TotalByDetectionMethod.fromJson(String str) =>
      TotalByDetectionMethod.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory TotalByDetectionMethod.fromMap(Map<String, dynamic> json) =>
      TotalByDetectionMethod(
        detectedByAi: json["detected_by_ai"],
        detectedBySecurity: json["detected_by_security"],
      );

  Map<String, dynamic> toMap() => {
    "detected_by_ai": detectedByAi,
    "detected_by_security": detectedBySecurity,
  };
}
