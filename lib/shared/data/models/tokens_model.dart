import 'dart:convert';

class TokensModel {
  final String accessToken;
  final String? refreshToken;
  final DateTime accessTokenExpiresAt;
  final DateTime? refreshTokenExpiresAt;

  TokensModel({
    required this.accessToken,
    required this.refreshToken,
    required this.accessTokenExpiresAt,
    required this.refreshTokenExpiresAt,
  });

  TokensModel copyWith({
    String? accessToken,
    String? refreshToken,
    DateTime? accessTokenExpiresAt,
    DateTime? refreshTokenExpiresAt,
  }) => TokensModel(
    accessToken: accessToken ?? this.accessToken,
    refreshToken: refreshToken ?? this.refreshToken,
    accessTokenExpiresAt: accessTokenExpiresAt ?? this.accessTokenExpiresAt,
    refreshTokenExpiresAt: refreshTokenExpiresAt ?? this.refreshTokenExpiresAt,
  );

  factory TokensModel.fromJson(String str) =>
      TokensModel.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory TokensModel.fromMap(Map<String, dynamic> json) => TokensModel(
    accessToken: json["access_token"],
    refreshToken: json["refresh_token"],
    accessTokenExpiresAt: DateTime.parse(json["access_token_expires_at"]),
    refreshTokenExpiresAt: DateTime.tryParse(
      "${json["refresh_token_expires_at"]}",
    ),
  );

  Map<String, dynamic> toMap() => {
    "access_token": accessToken,
    "refresh_token": refreshToken,
    "access_token_expires_at": accessTokenExpiresAt.toIso8601String(),
    "refresh_token_expires_at": refreshTokenExpiresAt?.toIso8601String(),
  };
}
