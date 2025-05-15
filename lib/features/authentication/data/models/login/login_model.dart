import 'dart:convert';

import '../../../../../shared/data/models/tokens_model.dart';
import '../../../../../shared/data/models/channels_credentials_model.dart';

class LoginModel {
  final bool success;
  final String message;
  final Data data;

  LoginModel({
    required this.success,
    required this.message,
    required this.data,
  });

  LoginModel copyWith({bool? success, String? message, Data? data}) =>
      LoginModel(
        success: success ?? this.success,
        message: message ?? this.message,
        data: data ?? this.data,
      );

  factory LoginModel.fromJson(String str) =>
      LoginModel.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory LoginModel.fromMap(Map<String, dynamic> json) => LoginModel(
    success: json["success"],
    message: json["message"],
    data: Data.fromMap(json["data"]),
  );

  Map<String, dynamic> toMap() => {
    "success": success,
    "message": message,
    "data": data.toMap(),
  };
}

class Data {
  final ChannelsCredentialsModel channelsModel;
  final TokensModel tokensModel;

  Data({required this.channelsModel, required this.tokensModel});

  Data copyWith({
    ChannelsCredentialsModel? channelsModel,
    TokensModel? tokensModel,
  }) => Data(
    channelsModel: channelsModel ?? this.channelsModel,
    tokensModel: tokensModel ?? this.tokensModel,
  );

  factory Data.fromJson(String str) => Data.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory Data.fromMap(Map<String, dynamic> json) => Data(
    channelsModel: ChannelsCredentialsModel.fromMap(json),
    tokensModel: TokensModel.fromMap(json),
  );

  Map<String, dynamic> toMap() => {
    ...channelsModel.toMap(),
    ...tokensModel.toMap(),
  };
}
