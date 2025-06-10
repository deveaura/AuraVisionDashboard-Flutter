import 'dart:convert';

import 'log_model.dart';

class LogsModel {
  final int currentPage;
  final List<LogModel> logModels;
  final String? nextPageUrl;
  final int perPage;

  LogsModel({
    required this.currentPage,
    required this.logModels,
    required this.nextPageUrl,
    required this.perPage,
  });

  LogsModel copyWith({
    int? currentPage,
    List<LogModel>? logModels,
    String? nextPageUrl,
    int? perPage,
  }) => LogsModel(
    currentPage: currentPage ?? this.currentPage,
    logModels: logModels ?? this.logModels,
    nextPageUrl: nextPageUrl,
    perPage: perPage ?? this.perPage,
  );

  factory LogsModel.fromJson(String str) => LogsModel.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory LogsModel.fromMap(Map<String, dynamic> json) => LogsModel(
    currentPage: json["current_page"],
    logModels: List<LogModel>.from(
      json["data"].map((x) => LogModel.fromMap(x)),
    ),
    nextPageUrl: json["next_page_url"],
    perPage: json["per_page"],
  );

  Map<String, dynamic> toMap() => {
    "current_page": currentPage,
    "log_models": List<dynamic>.from(logModels.map((x) => x.toMap())),
    "next_page_url": nextPageUrl,
    "per_page": perPage,
  };
}
