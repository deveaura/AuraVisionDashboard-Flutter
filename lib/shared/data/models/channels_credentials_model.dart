import 'dart:convert';

class ChannelsCredentialsModel {
  final int userId;
  final int campusAreaId;

  ChannelsCredentialsModel({required this.userId, required this.campusAreaId});

  ChannelsCredentialsModel copyWith({int? userId, int? campusAreaId}) =>
      ChannelsCredentialsModel(
        userId: userId ?? this.userId,
        campusAreaId: campusAreaId ?? this.campusAreaId,
      );

  factory ChannelsCredentialsModel.fromJson(String str) =>
      ChannelsCredentialsModel.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory ChannelsCredentialsModel.fromMap(Map<String, dynamic> json) =>
      ChannelsCredentialsModel(
        userId: json["user_id"],
        campusAreaId: json["campus_area_id"],
      );

  Map<String, dynamic> toMap() => {
    "user_id": userId,
    "campus_area_id": campusAreaId,
  };
}
