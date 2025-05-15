import 'dart:convert';

import 'profile_model.dart';
import 'user_model.dart';

class RegisterModel {
  final bool success;
  final String message;
  final Data data;

  RegisterModel({
    required this.success,
    required this.message,
    required this.data,
  });

  RegisterModel copyWith({bool? success, String? message, Data? data}) =>
      RegisterModel(
        success: success ?? this.success,
        message: message ?? this.message,
        data: data ?? this.data,
      );

  factory RegisterModel.fromJson(String str) =>
      RegisterModel.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory RegisterModel.fromMap(Map<String, dynamic> json) => RegisterModel(
    success: json["success"],
    message: json["message"],
    data: Data.fromMap(json["data"]),
  );

  Map<String, dynamic> toMap() => {
    "success": success,
    "message": message,
    "data": data.toMap(),
  };
}

class Data {
  final UserModel user;
  final ProfileModel profile;

  Data({required this.user, required this.profile});

  Data copyWith({UserModel? user, ProfileModel? profile}) =>
      Data(user: user ?? this.user, profile: profile ?? this.profile);

  factory Data.fromJson(String str) => Data.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory Data.fromMap(Map<String, dynamic> json) => Data(
    user: UserModel.fromMap(json["user"]),
    profile: ProfileModel.fromMap(json["profile"]),
  );

  Map<String, dynamic> toMap() => {
    "user": user.toMap(),
    "profile": profile.toMap(),
  };
}
