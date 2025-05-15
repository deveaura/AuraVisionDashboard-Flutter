import 'dart:convert';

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

class CampusAreaModel {
  final int id;
  final String name;
  final String description;
  final int floors;

  CampusAreaModel({
    required this.id,
    required this.name,
    required this.description,
    required this.floors,
  });

  CampusAreaModel copyWith({
    int? id,
    String? name,
    String? description,
    int? floors,
  }) => CampusAreaModel(
    id: id ?? this.id,
    name: name ?? this.name,
    description: description ?? this.description,
    floors: floors ?? this.floors,
  );

  factory CampusAreaModel.fromJson(String str) =>
      CampusAreaModel.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory CampusAreaModel.fromMap(Map<String, dynamic> json) => CampusAreaModel(
    id: json["id"],
    name: json["name"],
    description: json["description"],
    floors: int.parse(json["floors"]),
  );

  Map<String, dynamic> toMap() => {
    "id": id,
    "name": name,
    "description": description,
    "floors": floors.toString(),
  };
}
