import 'dart:convert';

import 'user_model.dart';

class UsersModel {
  final List<UserModel> userModels;
  final String? nextPageUrl;

  UsersModel({required this.userModels, required this.nextPageUrl});

  UsersModel copyWith({
    List<UserModel>? userModels,
    int? currentPage,
    String? nextPageUrl,
    int? perPage,
    int? total,
  }) => UsersModel(
    userModels: userModels ?? this.userModels,
    nextPageUrl: nextPageUrl ?? this.nextPageUrl,
  );

  factory UsersModel.fromJson(String str) =>
      UsersModel.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory UsersModel.fromMap(Map<String, dynamic> json) => UsersModel(
    userModels: List<UserModel>.from(
      json["data"].map((x) => UserModel.fromMap(x)),
    ),
    nextPageUrl: json["next_page_url"],
  );

  Map<String, dynamic> toMap() => {
    "user_models": List<dynamic>.from(userModels.map((x) => x.toMap())),
    "next_page_url": nextPageUrl,
  };
}
