import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../../../core/constants/api_urls.dart';
import '../../../../core/services/api_service.dart';
import '../../../../core/utilities/globals.dart';
import '../../../../shared/data/models/tokens_model.dart';
import '../models/login/login_model.dart';
import '../models/register/register_model.dart';
import '../models/security_questions/answer_model.dart';
import '../models/security_questions/security_questions_model.dart';

class AuthDatasource {
  Future<LoginModel> login(
    String username,
    String password,
    bool rememberMe,
  ) async {
    final result = await ApiService.post(
      url: ApiUrls.login,
      headers: {"X-Platform": "web"},
      data: FormData.fromMap({
        "username": username,
        "password": password,
        "remember_me": rememberMe ? 1 : 0,
      }),
    );
    return LoginModel.fromMap(result.data);
  }

  Future<RegisterModel> register(
    int roleId,
    int campusAreaId,
    String username,
    String password,
    String passwordConfirmation,
    String firstName,
    String lastName,
    String phoneNumber,
    String address,
    String jobTitle,
    Uint8List image,
  ) async {
    final result = await ApiService.post(
      url: ApiUrls.register,
      authToken: getIt.get<TokensModel>().accessToken,
      data: {
        "role_id": roleId,
        "campus_area_id": campusAreaId,
        "username": username,
        "password": password,
        "password_confirmation": passwordConfirmation,
        "first_name": firstName,
        "last_name": lastName,
        "phone_number": phoneNumber,
        "address": address,
        "job_title": jobTitle,
        "image": 'data:image/jpeg;base64,${base64Encode(image)}',
      },
    );
    return RegisterModel.fromMap(result.data);
  }

  Future<SecurityQuestionsModel> getAllSecurityQuestions() async {
    final result = await ApiService.get(
      url: ApiUrls.getAllSecurityQuestions,
      authToken: getIt.get<TokensModel>().accessToken,
    );
    return SecurityQuestionsModel.fromMap(result.data);
  }

  ///
  /// This endpoint gets the security questions that admins can use to
  /// set up their account with.
  ///
  Future<SecurityQuestionsModel> getAvailableSecurityQuestions() async {
    final result = await ApiService.get(
      url: ApiUrls.getAvailableSecurityQuestions,
      authToken: getIt.get<TokensModel>().accessToken,
    );
    return SecurityQuestionsModel.fromMap(result.data);
  }

  Future<SecurityQuestionsModel> getUserSecurityQuestions(
    String username,
  ) async {
    final result = await ApiService.post(
      url: ApiUrls.getUserSecurityQuestions,
      data: {"username": username},
    );
    return SecurityQuestionsModel.fromMap(result.data);
  }

  Future<bool> answerUserSecurityQuestions(
    String username,
    List<AnswerModel> answers,
    String password,
    String passwordConfirmation,
  ) async {
    final result = await ApiService.post(
      url: ApiUrls.answerUserSecurityQuestions,
      headers: {"X-Platform": "web"},
      data: {
        "username": username,
        "answers": answers.map((e) => e.toMap()).toList(),
        "password": password,
        "password_confirmation": passwordConfirmation,
      },
    );
    return result.data['success'] as bool;
  }
}
