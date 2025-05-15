import 'dart:convert';

import 'question_model.dart';

class SecurityQuestionsModel {
  final bool success;
  final String message;
  final List<QuestionModel> questions;

  SecurityQuestionsModel({
    required this.success,
    required this.message,
    required this.questions,
  });

  SecurityQuestionsModel copyWith({
    bool? success,
    String? message,
    List<QuestionModel>? questions,
  }) => SecurityQuestionsModel(
    success: success ?? this.success,
    message: message ?? this.message,
    questions: questions ?? this.questions,
  );

  factory SecurityQuestionsModel.fromJson(String str) =>
      SecurityQuestionsModel.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory SecurityQuestionsModel.fromMap(Map<String, dynamic> json) =>
      SecurityQuestionsModel(
        success: json["success"],
        message: json["message"],
        questions: List<QuestionModel>.from(
          json["questions"].map((x) => QuestionModel.fromMap(x)),
        ),
      );

  Map<String, dynamic> toMap() => {
    "success": success,
    "message": message,
    "questions": List<dynamic>.from(questions.map((x) => x.toMap())),
  };
}
