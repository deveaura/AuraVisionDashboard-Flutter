import 'dart:convert';

import '../../../users/data/models/user_model.dart';

class LogModel {
  final int id;
  final int userId;
  final String event;
  final String url;
  final String method;
  final String ip;
  final String userAgent;
  final DateTime createdAt;
  final DateTime updatedAt;
  final UserModel user;

  LogModel({
    required this.id,
    required this.userId,
    required this.event,
    required this.url,
    required this.method,
    required this.ip,
    required this.userAgent,
    required this.createdAt,
    required this.updatedAt,
    required this.user,
  });

  LogModel copyWith({
    int? id,
    int? userId,
    String? event,
    String? url,
    String? method,
    String? ip,
    String? userAgent,
    DateTime? createdAt,
    DateTime? updatedAt,
    UserModel? user,
  }) => LogModel(
    id: id ?? this.id,
    userId: userId ?? this.userId,
    event: event ?? this.event,
    url: url ?? this.url,
    method: method ?? this.method,
    ip: ip ?? this.ip,
    userAgent: userAgent ?? this.userAgent,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    user: user ?? this.user,
  );

  factory LogModel.fromJson(String str) => LogModel.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory LogModel.fromMap(Map<String, dynamic> json) => LogModel(
    id: json["id"],
    userId: json["user_id"],
    event: json["event"],
    url: json["url"],
    method: json["method"],
    ip: json["ip"],
    userAgent: json["user_agent"],
    createdAt: DateTime.parse(json["created_at"]),
    updatedAt: DateTime.parse(json["updated_at"]),
    user: UserModel.fromMap(json["user"]),
  );

  Map<String, dynamic> toMap() => {
    "id": id,
    "user_id": userId,
    "event": event,
    "url": url,
    "method": method,
    "ip": ip,
    "user_agent": userAgent,
    "created_at": createdAt.toIso8601String(),
    "updated_at": updatedAt.toIso8601String(),
    "user": user.toMap(),
  };
}
