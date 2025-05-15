import 'dart:convert';

class QuestionModel {
  final int id;
  final String question;

  QuestionModel({required this.id, required this.question});

  QuestionModel copyWith({int? id, String? question}) =>
      QuestionModel(id: id ?? this.id, question: question ?? this.question);

  factory QuestionModel.fromJson(String str) =>
      QuestionModel.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory QuestionModel.fromMap(Map<String, dynamic> json) =>
      QuestionModel(id: json["id"], question: json["question"]);

  Map<String, dynamic> toMap() => {"id": id, "question": question};
}
