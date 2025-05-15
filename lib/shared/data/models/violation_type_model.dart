import 'dart:convert';

class ViolationTypeModel {
  final int id;
  final String name;
  final String priority;
  final String description;
  final DateTime createdAt;
  final DateTime updatedAt;

  ViolationTypeModel({
    required this.id,
    required this.name,
    required this.priority,
    required this.description,
    required this.createdAt,
    required this.updatedAt,
  });

  ViolationTypeModel copyWith({
    int? id,
    String? name,
    String? priority,
    String? description,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => ViolationTypeModel(
    id: id ?? this.id,
    name: name ?? this.name,
    priority: priority ?? this.priority,
    description: description ?? this.description,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );

  factory ViolationTypeModel.fromJson(String str) =>
      ViolationTypeModel.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory ViolationTypeModel.fromMap(Map<String, dynamic> json) =>
      ViolationTypeModel(
        id: json["id"],
        name: json["name"],
        priority: json["priority"],
        description: json["description"],
        createdAt: DateTime.parse(json["created_at"]),
        updatedAt: DateTime.parse(json["updated_at"]),
      );

  Map<String, dynamic> toMap() => {
    "id": id,
    "name": name,
    "priority": priority,
    "description": description,
    "created_at": createdAt.toIso8601String(),
    "updated_at": updatedAt.toIso8601String(),
  };
}
