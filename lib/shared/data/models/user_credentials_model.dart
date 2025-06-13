import 'dart:convert';

class UserCredentialsModel {
  final int userId;
  final int campusAreaId;

  UserCredentialsModel({required this.userId, required this.campusAreaId});

  UserCredentialsModel copyWith({int? userId, int? campusAreaId}) =>
      UserCredentialsModel(
        userId: userId ?? this.userId,
        campusAreaId: campusAreaId ?? this.campusAreaId,
      );

  factory UserCredentialsModel.fromJson(String str) =>
      UserCredentialsModel.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory UserCredentialsModel.fromMap(Map<String, dynamic> json) =>
      UserCredentialsModel(
        userId: json["user_id"],
        campusAreaId: json["campus_area_id"],
      );

  Map<String, dynamic> toMap() => {
    "user_id": userId,
    "campus_area_id": campusAreaId,
  };
}
