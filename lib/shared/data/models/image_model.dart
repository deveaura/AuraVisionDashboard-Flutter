import 'dart:convert';

class ImageModel {
  final String url;

  ImageModel({required this.url});

  ImageModel copyWith({String? url}) => ImageModel(url: url ?? this.url);

  factory ImageModel.fromJson(String str) =>
      ImageModel.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory ImageModel.fromMap(Map<String, dynamic> json) =>
      ImageModel(url: json["url"]);

  Map<String, dynamic> toMap() => {"url": url};
}
