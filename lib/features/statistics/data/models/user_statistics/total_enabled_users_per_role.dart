part of '../statistics_model.dart';

class TotalEnabledUsersPerRole {
  final String role;
  final int count;

  TotalEnabledUsersPerRole({required this.role, required this.count});

  TotalEnabledUsersPerRole copyWith({String? role, int? count}) =>
      TotalEnabledUsersPerRole(
        role: role ?? this.role,
        count: count ?? this.count,
      );

  factory TotalEnabledUsersPerRole.fromJson(String str) =>
      TotalEnabledUsersPerRole.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory TotalEnabledUsersPerRole.fromMap(Map<String, dynamic> json) =>
      TotalEnabledUsersPerRole(role: json["role"], count: json["count"]);

  Map<String, dynamic> toMap() => {"role": role, "count": count};
}
