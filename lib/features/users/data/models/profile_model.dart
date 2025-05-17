import 'dart:convert';

import '../../../../shared/data/models/image_model.dart';

class ProfileModel {
  final int id;
  final int userId;
  final String firstName;
  final String lastName;
  final String phoneNumber;
  final String address;
  final String jobTitle;
  final DateTime createdAt;
  final DateTime updatedAt;
  final ImageModel image;

  ProfileModel({
    required this.id,
    required this.userId,
    required this.firstName,
    required this.lastName,
    required this.phoneNumber,
    required this.address,
    required this.jobTitle,
    required this.createdAt,
    required this.updatedAt,
    required this.image,
  });

  ProfileModel copyWith({
    int? id,
    int? userId,
    String? firstName,
    String? lastName,
    String? phoneNumber,
    String? address,
    String? jobTitle,
    DateTime? createdAt,
    DateTime? updatedAt,
    ImageModel? image,
  }) => ProfileModel(
    id: id ?? this.id,
    userId: userId ?? this.userId,
    firstName: firstName ?? this.firstName,
    lastName: lastName ?? this.lastName,
    phoneNumber: phoneNumber ?? this.phoneNumber,
    address: address ?? this.address,
    jobTitle: jobTitle ?? this.jobTitle,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    image: image ?? this.image,
  );

  factory ProfileModel.fromJson(String str) =>
      ProfileModel.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory ProfileModel.fromMap(Map<String, dynamic> json) => ProfileModel(
    id: json["id"],
    userId: json["user_id"],
    firstName: json["first_name"],
    lastName: json["last_name"],
    phoneNumber: json["phone_number"],
    address: json["address"],
    jobTitle: json["job_title"],
    createdAt: DateTime.parse(json["created_at"]),
    updatedAt: DateTime.parse(json["updated_at"]),
    image: ImageModel.fromMap(json["image"]),
  );

  Map<String, dynamic> toMap() => {
    "id": id,
    "user_id": userId,
    "first_name": firstName,
    "last_name": lastName,
    "phone_number": phoneNumber,
    "address": address,
    "job_title": jobTitle,
    "created_at": createdAt.toIso8601String(),
    "updated_at": updatedAt.toIso8601String(),
    "image": image.toMap(),
  };
}
