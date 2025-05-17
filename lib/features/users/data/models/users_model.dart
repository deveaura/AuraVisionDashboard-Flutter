import 'dart:convert';

import 'user_model.dart';

class UsersModel {
  final List<UserModel> userModels;
  final int currentPage;
  final String nextPageUrl;
  final int perPage;
  final int total;

  UsersModel({
    required this.userModels,
    required this.currentPage,
    required this.nextPageUrl,
    required this.perPage,
    required this.total,
  });

  UsersModel copyWith({
    List<UserModel>? userModels,
    int? currentPage,
    String? nextPageUrl,
    int? perPage,
    int? total,
  }) => UsersModel(
    userModels: userModels ?? this.userModels,
    currentPage: currentPage ?? this.currentPage,
    nextPageUrl: nextPageUrl ?? this.nextPageUrl,
    perPage: perPage ?? this.perPage,
    total: total ?? this.total,
  );

  factory UsersModel.fromJson(String str) =>
      UsersModel.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory UsersModel.fromMap(Map<String, dynamic> json) => UsersModel(
    userModels: List<UserModel>.from(
      json["data"].map((x) => UserModel.fromMap(x)),
    ),
    currentPage: json["current_page"],
    nextPageUrl: json["next_page_url"],
    perPage: json["per_page"],
    total: json["total"],
  );

  Map<String, dynamic> toMap() => {
    "user_models": List<dynamic>.from(userModels.map((x) => x.toMap())),
    "current_page": currentPage,
    "next_page_url": nextPageUrl,
    "per_page": perPage,
    "total": total,
  };
}
