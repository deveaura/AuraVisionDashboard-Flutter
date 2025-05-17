import 'dart:convert';

import 'violation_model.dart';

class ViolationsModel {
  final List<ViolationModel> violationModels;
  final int currentPage;
  final String nextPageUrl;
  final int perPage;
  final int total;

  ViolationsModel({
    required this.violationModels,
    required this.currentPage,
    required this.nextPageUrl,
    required this.perPage,
    required this.total,
  });

  ViolationsModel copyWith({
    List<ViolationModel>? violationModels,
    int? currentPage,
    String? nextPageUrl,
    int? perPage,
    int? total,
  }) => ViolationsModel(
    violationModels: violationModels ?? this.violationModels,
    currentPage: currentPage ?? this.currentPage,
    nextPageUrl: nextPageUrl ?? this.nextPageUrl,
    perPage: perPage ?? this.perPage,
    total: total ?? this.total,
  );

  factory ViolationsModel.fromJson(String str) =>
      ViolationsModel.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory ViolationsModel.fromMap(Map<String, dynamic> json) => ViolationsModel(
    violationModels: List<ViolationModel>.from(
      json["data"].map((x) => ViolationModel.fromMap(x)),
    ),
    currentPage: json["current_page"],
    nextPageUrl: json["next_page_url"],
    perPage: json["per_page"],
    total: json["total"],
  );

  Map<String, dynamic> toMap() => {
    "data": List<dynamic>.from(violationModels.map((x) => x.toMap())),
    "current_page": currentPage,
    "next_page_url": nextPageUrl,
    "per_page": perPage,
    "total": total,
  };
}

class User {
  final int id;
  final int roleId;
  final int campusAreaId;
  final String username;
  final String status;
  final DateTime createdAt;
  final DateTime updatedAt;

  User({
    required this.id,
    required this.roleId,
    required this.campusAreaId,
    required this.username,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  User copyWith({
    int? id,
    int? roleId,
    int? campusAreaId,
    String? username,
    String? status,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => User(
    id: id ?? this.id,
    roleId: roleId ?? this.roleId,
    campusAreaId: campusAreaId ?? this.campusAreaId,
    username: username ?? this.username,
    status: status ?? this.status,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );

  factory User.fromJson(String str) => User.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory User.fromMap(Map<String, dynamic> json) => User(
    id: json["id"],
    roleId: json["role_id"],
    campusAreaId: json["campus_area_id"],
    username: json["username"],
    status: json["status"],
    createdAt: DateTime.parse(json["created_at"]),
    updatedAt: DateTime.parse(json["updated_at"]),
  );

  Map<String, dynamic> toMap() => {
    "id": id,
    "role_id": roleId,
    "campus_area_id": campusAreaId,
    "username": username,
    "status": status,
    "created_at": createdAt.toIso8601String(),
    "updated_at": updatedAt.toIso8601String(),
  };
}

class ViolationType {
  final int id;
  final String name;
  final String priority;
  final String description;
  final DateTime createdAt;
  final DateTime updatedAt;

  ViolationType({
    required this.id,
    required this.name,
    required this.priority,
    required this.description,
    required this.createdAt,
    required this.updatedAt,
  });

  ViolationType copyWith({
    int? id,
    String? name,
    String? priority,
    String? description,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => ViolationType(
    id: id ?? this.id,
    name: name ?? this.name,
    priority: priority ?? this.priority,
    description: description ?? this.description,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );

  factory ViolationType.fromJson(String str) =>
      ViolationType.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory ViolationType.fromMap(Map<String, dynamic> json) => ViolationType(
    id: json["id"],
    name: json["name"],
    priority: json["priority"],
    description: json["description"],
    createdAt: DateTime.parse(json["created_at"]),
    updatedAt: DateTime.parse(json["updated_at"]),
  );

  Map<String, dynamic> toMap() => {
    "id": id,
    "name": name,
    "priority": priority,
    "description": description,
    "created_at": createdAt.toIso8601String(),
    "updated_at": updatedAt.toIso8601String(),
  };
}
