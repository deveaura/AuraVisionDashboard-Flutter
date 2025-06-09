import 'dart:convert';

import '../../../cameras/data/models/camera_model.dart';
import '../../../campus_areas/data/models/campus_area_model.dart';
import '../../../../shared/data/models/image_model.dart';
import '../../../users/data/models/user_model.dart';

class ViolationModel {
  final int id;
  final int? userId;
  final int campusAreaId;
  final int? cameraId;
  final int violationTypeId;
  final String status;
  final String? notes;
  final List<String> studentsInfo;
  final String? videoUrl;
  final String detectedBy;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String humanizedTime;
  final UserModel? user;
  final CameraModel? camera;
  final CampusAreaModel campusArea;
  final List<ImageModel> images;

  ViolationModel({
    required this.id,
    required this.userId,
    required this.campusAreaId,
    required this.cameraId,
    required this.violationTypeId,
    required this.status,
    required this.notes,
    required this.studentsInfo,
    required this.videoUrl,
    required this.detectedBy,
    required this.createdAt,
    required this.updatedAt,
    required this.humanizedTime,
    required this.user,
    required this.camera,
    required this.campusArea,
    required this.images,
  });

  ViolationModel copyWith({
    int? id,
    int? userId,
    int? campusAreaId,
    int? cameraId,
    int? violationTypeId,
    String? status,
    String? notes,
    List<String>? studentsInfo,
    String? videoUrl,
    String? detectedBy,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? humanizedTime,
    UserModel? user,
    CameraModel? camera,
    CampusAreaModel? campusArea,
    List<ImageModel>? images,
  }) => ViolationModel(
    id: id ?? this.id,
    userId: userId ?? this.userId,
    campusAreaId: campusAreaId ?? this.campusAreaId,
    cameraId: cameraId ?? this.cameraId,
    violationTypeId: violationTypeId ?? this.violationTypeId,
    status: status ?? this.status,
    notes: notes ?? this.notes,
    studentsInfo: studentsInfo ?? this.studentsInfo,
    videoUrl: videoUrl ?? this.videoUrl,
    detectedBy: detectedBy ?? this.detectedBy,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    humanizedTime: humanizedTime ?? this.humanizedTime,
    user: user ?? this.user,
    camera: camera ?? this.camera,
    campusArea: campusArea ?? this.campusArea,
    images: images ?? this.images,
  );

  factory ViolationModel.fromJson(String str) =>
      ViolationModel.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory ViolationModel.fromMap(Map<String, dynamic> json) => ViolationModel(
    id: json["id"],
    userId: json["user_id"],
    campusAreaId: json["campus_area_id"],
    cameraId: json["camera_id"],
    violationTypeId: json["violation_type_id"],
    status: json["status"],
    notes: json["notes"],
    studentsInfo:
        (json["students_info"] != null)
            ? List<String>.from(json["students_info"].map((x) => x))
            : [],
    videoUrl: json["video_url"],
    detectedBy: json["detected_by"],
    createdAt: DateTime.parse(json["created_at"]),
    updatedAt: DateTime.parse(json["updated_at"]),
    humanizedTime: json["humanized_time"],
    user: (json["user"] != null) ? UserModel.fromMap(json["user"]) : null,
    camera:
        (json["camera"] != null) ? CameraModel.fromMap(json["camera"]) : null,
    campusArea: CampusAreaModel.fromMap(json["campus_area"]),
    images: List<ImageModel>.from(
      json["images"].map((x) => ImageModel.fromMap(x)),
    ),
  );

  Map<String, dynamic> toMap() => {
    "id": id,
    "user_id": userId,
    "campus_area_id": campusAreaId,
    "camera_id": cameraId,
    "violation_type_id": violationTypeId,
    "status": status,
    "notes": notes,
    "students_info": List<dynamic>.from(studentsInfo.map((x) => x)),
    "video_url": videoUrl,
    "detected_by": detectedBy,
    "created_at": createdAt.toIso8601String(),
    "updated_at": updatedAt.toIso8601String(),
    "humanized_time": humanizedTime,
    "user": user?.toMap(),
    "camera": camera?.toMap(),
    "campus_area": campusArea.toMap(),
    "images": List<dynamic>.from(images.map((x) => x.toMap())),
  };
}
