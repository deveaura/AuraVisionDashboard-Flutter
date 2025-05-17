import 'dart:convert';

class ServerUpModel {
  final bool success;
  final Data data;

  ServerUpModel({required this.success, required this.data});

  ServerUpModel copyWith({bool? success, dynamic message, Data? data}) =>
      ServerUpModel(success: success ?? this.success, data: data ?? this.data);

  factory ServerUpModel.fromJson(String str) =>
      ServerUpModel.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory ServerUpModel.fromMap(Map<String, dynamic> json) =>
      ServerUpModel(success: json["success"], data: Data.fromMap(json["data"]));

  Map<String, dynamic> toMap() => {"success": success, "data": data.toMap()};
}

class Data {
  final String status;
  final DateTime timestamp;

  Data({required this.status, required this.timestamp});

  Data copyWith({String? status, DateTime? timestamp}) => Data(
    status: status ?? this.status,
    timestamp: timestamp ?? this.timestamp,
  );

  factory Data.fromJson(String str) => Data.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory Data.fromMap(Map<String, dynamic> json) => Data(
    status: json["status"],
    timestamp: DateTime.parse(json["timestamp"]),
  );

  Map<String, dynamic> toMap() => {
    "status": status,
    "timestamp": timestamp.toIso8601String(),
  };
}
