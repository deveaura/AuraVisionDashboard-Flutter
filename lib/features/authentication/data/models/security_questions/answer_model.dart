import 'dart:convert';

class AnswerModel {
  final int questionsId;
  final String answer;

  AnswerModel({required this.questionsId, required this.answer});

  AnswerModel copyWith({int? questionsId, String? answer}) => AnswerModel(
    questionsId: questionsId ?? this.questionsId,
    answer: answer ?? this.answer,
  );

  factory AnswerModel.fromJson(String str) =>
      AnswerModel.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory AnswerModel.fromMap(Map<String, dynamic> json) =>
      AnswerModel(questionsId: json["id"], answer: json["answer"]);

  Map<String, dynamic> toMap() => {
    "question_id": questionsId,
    "answer": answer,
  };
}
