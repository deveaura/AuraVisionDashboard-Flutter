import 'dart:convert';

import '../../../campus_areas/data/models/campus_areas_model.dart';

class CameraModel {
  final int id;
  final int campusAreaId;
  final String? imageUrl;
  final String name;
  final String ip;
  final String port;
  final String floor;
  final String description;
  final DateTime createdAt;
  final DateTime updatedAt;
  final CampusAreaModel? campusArea;

  CameraModel({
    required this.id,
    required this.campusAreaId,
    required this.imageUrl,
    required this.name,
    required this.ip,
    required this.port,
    required this.floor,
    required this.description,
    required this.createdAt,
    required this.updatedAt,
    required this.campusArea,
  });

  CameraModel copyWith({
    int? id,
    int? campusAreaId,
    String? imageUrl,
    String? name,
    String? ip,
    String? port,
    String? floor,
    String? description,
    DateTime? createdAt,
    DateTime? updatedAt,
    CampusAreaModel? campusArea,
  }) => CameraModel(
    id: id ?? this.id,
    campusAreaId: campusAreaId ?? this.campusAreaId,
    imageUrl: imageUrl ?? this.imageUrl,
    name: name ?? this.name,
    ip: ip ?? this.ip,
    port: port ?? this.port,
    floor: floor ?? this.floor,
    description: description ?? this.description,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    campusArea: campusArea ?? this.campusArea,
  );

  factory CameraModel.fromJson(String str) =>
      CameraModel.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory CameraModel.fromMap(Map<String, dynamic> json) => CameraModel(
    id: json["id"],
    campusAreaId: json["campus_area_id"],
    imageUrl: (json["image"] != null) ? json["image"]["url"] : null,
    name: json["name"],
    ip: json["ip"],
    port: json["port"],
    floor: json["floor"],
    description: json["description"],
    createdAt: DateTime.parse(json["created_at"]),
    updatedAt: DateTime.parse(json["updated_at"]),
    campusArea:
        (json["campus_area"] != null)
            ? CampusAreaModel.fromMap(json["campus_area"])
            : null,
  );

  Map<String, dynamic> toMap() => {
    "id": id,
    "campus_area_id": campusAreaId,
    "image": {"url": imageUrl},
    "name": name,
    "ip": ip,
    "port": port,
    "floor": floor,
    "description": description,
    "created_at": createdAt.toIso8601String(),
    "updated_at": updatedAt.toIso8601String(),
  };
}
