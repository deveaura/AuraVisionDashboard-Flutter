import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/utilities/failure.dart';
import '../datasources/auth_datasource.dart';
import '../models/login/login_model.dart';
import '../models/register/register_model.dart';
import '../models/security_questions/answer_model.dart';
import '../models/security_questions/security_questions_model.dart';

class AuthRepository {
  final _datasource = AuthDatasource();

  TaskEither<Failure, LoginModel> login({
    required String username,
    required String password,
    required bool rememberMe,
  }) {
    return TaskEither.tryCatch(
      () async {
        return await _datasource.login(username, password, rememberMe);
      },
      (error, stackTrace) {
        if (error is! DioException) {
          debugPrint("Error: $error \n StackTrace: $stackTrace");
        }
        return Failure.handleError(error);
      },
    );
  }

  TaskEither<Failure, RegisterModel> register({
    required int roleId,
    required int campusAreaId,
    required String username,
    required String password,
    required String passwordConfirmation,
    required String firstName,
    required String lastName,
    required String phoneNumber,
    required String address,
    required String jobTitle,
    required Uint8List image,
  }) {
    return TaskEither.tryCatch(
      () async {
        return await _datasource.register(
          roleId,
          campusAreaId,
          username,
          password,
          passwordConfirmation,
          firstName,
          lastName,
          phoneNumber,
          address,
          jobTitle,
          image,
        );
      },
      (error, stackTrace) {
        if (error is! DioException) {
          debugPrint("Error: $error \n StackTrace: $stackTrace");
        }
        return Failure.handleError(error);
      },
    );
  }

  TaskEither<Failure, SecurityQuestionsModel> getAllSecurityQuestions() {
    return TaskEither.tryCatch(
      () async {
        return await _datasource.getAllSecurityQuestions();
      },
      (error, stackTrace) {
        if (error is! DioException) {
          debugPrint("Error: $error \n StackTrace: $stackTrace");
        }
        return Failure.handleError(error);
      },
    );
  }

  ///
  /// This endpoint gets the security questions that admins can use to
  /// set up their account with.
  ///
  TaskEither<Failure, SecurityQuestionsModel> getAvailableSecurityQuestions() {
    return TaskEither.tryCatch(
      () async {
        return await _datasource.getAvailableSecurityQuestions();
      },
      (error, stackTrace) {
        if (error is! DioException) {
          debugPrint("Error: $error \n StackTrace: $stackTrace");
        }
        return Failure.handleError(error);
      },
    );
  }

  TaskEither<Failure, SecurityQuestionsModel> getUserSecurityQuestions({
    required String username,
  }) {
    return TaskEither.tryCatch(
      () async {
        return await _datasource.getUserSecurityQuestions(username);
      },
      (error, stackTrace) {
        if (error is! DioException) {
          debugPrint("Error: $error \n StackTrace: $stackTrace");
        }
        return Failure.handleError(error);
      },
    );
  }

  TaskEither<Failure, bool> answerUserSecurityQuestions({
    required String username,
    required List<AnswerModel> answers,
    required String password,
    required String passwordConfirmation,
  }) {
    return TaskEither.tryCatch(
      () async {
        return await _datasource.answerUserSecurityQuestions(
          username,
          answers,
          password,
          passwordConfirmation,
        );
      },
      (error, stackTrace) {
        if (error is! DioException) {
          debugPrint("Error: $error \n StackTrace: $stackTrace");
        }
        return Failure.handleError(error);
      },
    );
  }
}
