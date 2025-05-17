import 'dart:convert';

import 'campus_area_model.dart';

class CampusAreasModel {
  final List<CampusAreaModel> campusAreas;

  CampusAreasModel({required this.campusAreas});

  CampusAreasModel copyWith({List<CampusAreaModel>? campusAreas}) =>
      CampusAreasModel(campusAreas: campusAreas ?? this.campusAreas);

  factory CampusAreasModel.fromJson(String str) =>
      CampusAreasModel.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory CampusAreasModel.fromMap(Map<String, dynamic> json) =>
      CampusAreasModel(
        campusAreas: List<CampusAreaModel>.from(
          json["data"].map((x) => CampusAreaModel.fromMap(x)),
        ),
      );

  Map<String, dynamic> toMap() => {
    "data": List<dynamic>.from(campusAreas.map((x) => x.toMap())),
  };
}
