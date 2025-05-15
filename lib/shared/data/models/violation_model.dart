import 'dart:convert';

import '../../../features/cameras/data/models/camera_model.dart';
import 'image_model.dart';
import 'violation_type_model.dart';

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
  final CameraModel? camera;
  final ViolationTypeModel violationType;
  final List<ImageModel> images;
  bool isPusherGenerated;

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
    required this.camera,
    required this.violationType,
    required this.images,
    this.isPusherGenerated = false,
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
    CameraModel? camera,
    ViolationTypeModel? violationType,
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
    camera: camera ?? this.camera,
    violationType: violationType ?? this.violationType,
    images: images ?? this.images,
  );

  factory ViolationModel.fromJson(String str) =>
      ViolationModel.fromMap(json.decode(str)['violation']);

  String toJson() => json.encode(toMap());

  factory ViolationModel.fromMap(Map<String, dynamic> json) => ViolationModel(
    id: json["id"],
    userId: json["user_id"],
    campusAreaId: json["campus_area_id"],
    cameraId: json["camera_id"],
    violationTypeId: json["violation_type_id"],
    status: json["status"],
    notes: json["notes"],
    studentsInfo: (json["students_info"] ?? []).map((x) => x).toList(),
    videoUrl: json["video_url"],
    detectedBy: json["detected_by"],
    createdAt: DateTime.parse(json["created_at"]),
    updatedAt: DateTime.parse(json["updated_at"]),
    humanizedTime: json["humanized_time"],
    camera:
        (json["camera"] == null) ? null : CameraModel.fromMap(json["camera"]),
    violationType: ViolationTypeModel.fromMap(json["violation_type"]),
    images: (json["images"] ?? []).map((x) => ImageModel.fromMap(x)).toList(),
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
    "camera": camera?.toMap(),
    "violation_type": violationType.toMap(),
    "images": List<dynamic>.from(images.map((x) => x)),
  };
}
