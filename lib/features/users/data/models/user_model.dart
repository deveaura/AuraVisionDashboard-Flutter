import 'dart:convert';

import '../../../campus_areas/data/models/campus_area_model.dart';
import 'profile_model.dart';

class UserModel {
  final int id;
  final int roleId;
  final int campusAreaId;
  final String username;

  /// Evaluates to `true` if the user account is "enabled", and false otherwise
  final bool status;
  final DateTime createdAt;
  final DateTime updatedAt;
  final CampusAreaModel? campusArea;
  final ProfileModel? profile;

  UserModel({
    required this.id,
    required this.roleId,
    required this.campusAreaId,
    required this.username,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    required this.campusArea,
    required this.profile,
  });

  UserModel copyWith({
    int? id,
    int? roleId,
    int? campusAreaId,
    String? username,
    bool? status,
    DateTime? createdAt,
    DateTime? updatedAt,
    CampusAreaModel? campusArea,
    ProfileModel? profile,
  }) => UserModel(
    id: id ?? this.id,
    roleId: roleId ?? this.roleId,
    campusAreaId: campusAreaId ?? this.campusAreaId,
    username: username ?? this.username,
    status: status ?? this.status,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    campusArea: campusArea ?? this.campusArea,
    profile: profile ?? this.profile,
  );

  factory UserModel.fromJson(String str) => UserModel.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory UserModel.fromMap(Map<String, dynamic> json) => UserModel(
    id: json["id"],
    roleId: json["role_id"],
    campusAreaId: json["campus_area_id"],
    username: json["username"],
    status: (json["status"] == "enabled") ? true : false,
    createdAt: DateTime.parse(json["created_at"]),
    updatedAt: DateTime.parse(json["updated_at"]),
    profile:
        (json["profile"] != null)
            ? ProfileModel.fromMap(json["profile"])
            : null,
    campusArea:
        (json["campus_area"] != null)
            ? CampusAreaModel.fromMap(json["campus_area"])
            : null,
  );

  Map<String, dynamic> toMap() => {
    "id": id,
    "role_id": roleId,
    "campus_area_id": campusAreaId,
    "username": username,
    "status": status ? "enabled" : "disabled",
    "created_at": createdAt.toIso8601String(),
    "updated_at": updatedAt.toIso8601String(),
    "campus_area": campusArea!.toMap(),
    "profile": profile!.toMap(),
  };
}
