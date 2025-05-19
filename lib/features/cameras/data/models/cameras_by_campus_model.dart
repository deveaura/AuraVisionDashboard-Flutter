import 'dart:convert';

import 'camera_model.dart';

class CamerasByCampusModel {
  final int currentPage;
  final List<CameraModel> cameras;
  final String? nextPageUrl;
  final int perPage;
  final int total;

  const CamerasByCampusModel({
    required this.currentPage,
    required this.cameras,
    required this.nextPageUrl,
    required this.perPage,
    required this.total,
  });

  CamerasByCampusModel copyWith({
    int? currentPage,
    List<CameraModel>? cameras,
    String? nextPageUrl,
    int? perPage,
    dynamic prevPageUrl,
    int? total,
  }) => CamerasByCampusModel(
    currentPage: currentPage ?? this.currentPage,
    cameras: cameras ?? this.cameras,
    nextPageUrl: nextPageUrl ?? this.nextPageUrl,
    perPage: perPage ?? this.perPage,
    total: total ?? this.total,
  );

  factory CamerasByCampusModel.fromJson(String str) =>
      CamerasByCampusModel.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory CamerasByCampusModel.fromMap(Map<String, dynamic> json) =>
      CamerasByCampusModel(
        currentPage: json["current_page"],
        cameras: List<CameraModel>.from(
          json["data"].map((x) => CameraModel.fromMap(x)),
        ),
        nextPageUrl: json["next_page_url"],
        perPage: json["per_page"],
        total: json["total"],
      );

  Map<String, dynamic> toMap() => {
    "current_page": currentPage,
    "data": List<dynamic>.from(cameras.map((x) => x.toMap())),
    "next_page_url": nextPageUrl,
    "per_page": perPage,
    "total": total,
  };
}
