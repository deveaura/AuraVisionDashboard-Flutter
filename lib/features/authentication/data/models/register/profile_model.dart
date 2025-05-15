import 'dart:convert';

import '../../../../../shared/data/models/image_model.dart';

class ProfileModel {
  final String firstName;
  final String lastName;
  final String phoneNumber;
  final String address;
  final String jobTitle;
  final int userId;
  final DateTime updatedAt;
  final DateTime createdAt;
  final int id;
  final ImageModel image;

  ProfileModel({
    required this.firstName,
    required this.lastName,
    required this.phoneNumber,
    required this.address,
    required this.jobTitle,
    required this.userId,
    required this.updatedAt,
    required this.createdAt,
    required this.id,
    required this.image,
  });

  ProfileModel copyWith({
    String? firstName,
    String? lastName,
    String? phoneNumber,
    String? address,
    String? jobTitle,
    int? userId,
    DateTime? updatedAt,
    DateTime? createdAt,
    int? id,
    ImageModel? image,
  }) => ProfileModel(
    firstName: firstName ?? this.firstName,
    lastName: lastName ?? this.lastName,
    phoneNumber: phoneNumber ?? this.phoneNumber,
    address: address ?? this.address,
    jobTitle: jobTitle ?? this.jobTitle,
    userId: userId ?? this.userId,
    updatedAt: updatedAt ?? this.updatedAt,
    createdAt: createdAt ?? this.createdAt,
    id: id ?? this.id,
    image: image ?? this.image,
  );

  factory ProfileModel.fromJson(String str) =>
      ProfileModel.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory ProfileModel.fromMap(Map<String, dynamic> json) => ProfileModel(
    firstName: json["first_name"],
    lastName: json["last_name"],
    phoneNumber: json["phone_number"],
    address: json["address"],
    jobTitle: json["job_title"],
    userId: json["user_id"],
    updatedAt: DateTime.parse(json["updated_at"]),
    createdAt: DateTime.parse(json["created_at"]),
    id: json["id"],
    image: ImageModel.fromMap(json["image"]),
  );

  Map<String, dynamic> toMap() => {
    "first_name": firstName,
    "last_name": lastName,
    "phone_number": phoneNumber,
    "address": address,
    "job_title": jobTitle,
    "user_id": userId,
    "updated_at": updatedAt.toIso8601String(),
    "created_at": createdAt.toIso8601String(),
    "id": id,
    "image": image.toMap(),
  };
}
