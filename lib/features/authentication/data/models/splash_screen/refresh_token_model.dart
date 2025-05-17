import 'dart:convert';

import '../../../../../shared/data/models/tokens_model.dart';

class RefreshTokenModel {
  final bool success;
  final String message;
  final TokensModel data;

  RefreshTokenModel({
    required this.success,
    required this.message,
    required this.data,
  });

  RefreshTokenModel copyWith({
    bool? success,
    String? message,
    TokensModel? data,
  }) => RefreshTokenModel(
    success: success ?? this.success,
    message: message ?? this.message,
    data: data ?? this.data,
  );

  factory RefreshTokenModel.fromJson(String str) =>
      RefreshTokenModel.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory RefreshTokenModel.fromMap(Map<String, dynamic> json) =>
      RefreshTokenModel(
        success: json["success"],
        message: json["message"],
        data: TokensModel.fromMap(json["data"]),
      );

  Map<String, dynamic> toMap() => {
    "success": success,
    "message": message,
    "data": data.toMap(),
  };
}
