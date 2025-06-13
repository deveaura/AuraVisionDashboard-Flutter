import 'dart:convert';

class CampusAreaModel {
  final int id;
  final String name;
  final String description;
  final String floors;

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
    String? floors,
  }) => CampusAreaModel(
    id: id ?? this.id,
    name: name ?? this.name,
    description: description ?? this.description,
    floors: floors ?? this.floors,
  );

  /// Returns a [CampusAreaModel] with the given `id`, while all other attributes are empty [String]
  factory CampusAreaModel.withIdOnly(int id) =>
      CampusAreaModel(id: id, name: '', description: '', floors: '');

  factory CampusAreaModel.fromJson(String str) =>
      CampusAreaModel.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory CampusAreaModel.fromMap(Map<String, dynamic> json) => CampusAreaModel(
    id: json["id"],
    name: json["name"],
    description: json["description"],
    floors: json["floors"],
  );

  Map<String, dynamic> toMap() => {
    "id": id,
    "name": name,
    "description": description,
    "floors": floors,
  };
}
