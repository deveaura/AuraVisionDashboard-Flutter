import 'dart:convert';

class UserModel {
  final String roleId;
  final String username;
  final String campusAreaId;
  final DateTime updatedAt;
  final DateTime createdAt;
  final int id;

  UserModel({
    required this.roleId,
    required this.username,
    required this.campusAreaId,
    required this.updatedAt,
    required this.createdAt,
    required this.id,
  });

  UserModel copyWith({
    String? roleId,
    String? username,
    String? campusAreaId,
    DateTime? updatedAt,
    DateTime? createdAt,
    int? id,
  }) => UserModel(
    roleId: roleId ?? this.roleId,
    username: username ?? this.username,
    campusAreaId: campusAreaId ?? this.campusAreaId,
    updatedAt: updatedAt ?? this.updatedAt,
    createdAt: createdAt ?? this.createdAt,
    id: id ?? this.id,
  );

  factory UserModel.fromJson(String str) => UserModel.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory UserModel.fromMap(Map<String, dynamic> json) => UserModel(
    roleId: json["role_id"],
    username: json["username"],
    campusAreaId: json["campus_area_id"],
    updatedAt: DateTime.parse(json["updated_at"]),
    createdAt: DateTime.parse(json["created_at"]),
    id: json["id"],
  );

  Map<String, dynamic> toMap() => {
    "role_id": roleId,
    "username": username,
    "campus_area_id": campusAreaId,
    "updated_at": updatedAt.toIso8601String(),
    "created_at": createdAt.toIso8601String(),
    "id": id,
  };
}
