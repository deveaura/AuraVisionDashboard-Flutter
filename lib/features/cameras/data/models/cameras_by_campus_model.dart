import 'dart:convert';

import 'package:equatable/equatable.dart';

import 'camera_model.dart';

class CamerasByCampusModel extends Equatable {
  final int currentPage;
  final List<CameraModel> cameras;
  final dynamic nextPageUrl;
  final int perPage;
  final dynamic prevPageUrl;
  final int total;

  const CamerasByCampusModel({
    required this.currentPage,
    required this.cameras,
    required this.nextPageUrl,
    required this.perPage,
    required this.prevPageUrl,
    required this.total,
  });

  CamerasByCampusModel copyWith({
    int? currentPage,
    List<CameraModel>? cameras,
    dynamic nextPageUrl,
    int? perPage,
    dynamic prevPageUrl,
    int? total,
  }) => CamerasByCampusModel(
    currentPage: currentPage ?? this.currentPage,
    cameras: cameras ?? this.cameras,
    nextPageUrl: nextPageUrl ?? this.nextPageUrl,
    perPage: perPage ?? this.perPage,
    prevPageUrl: prevPageUrl ?? this.prevPageUrl,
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
        prevPageUrl: json["prev_page_url"],
        total: json["total"],
      );

  Map<String, dynamic> toMap() => {
    "current_page": currentPage,
    "data": List<dynamic>.from(cameras.map((x) => x.toMap())),
    "next_page_url": nextPageUrl,
    "per_page": perPage,
    "prev_page_url": prevPageUrl,
    "total": total,
  };

  @override
  List<Object?> get props => [
    currentPage,
    cameras,
    nextPageUrl,
    perPage,
    prevPageUrl,
    total,
  ];
}
