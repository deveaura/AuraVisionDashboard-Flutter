import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/utilities/failure.dart';
import '../datasources/security_questions_datasource.dart';
import '../models/security_questions/answer_model.dart';
import '../models/security_questions/security_questions_model.dart';

class SecurityQuestionsRepository {
  final _datasource = SecurityQuestionsDatasource();

  ///
  /// Returns instance of type `ForbiddenError` if a response with status code 403 is received
  ///
  TaskEither<Failure, bool> checkSecurityQuestions() {
    return TaskEither.tryCatch(
      () async {
        return await _datasource.checkSecurityQuestions();
      },
      (error, stackTrace) {
        if (error is! DioException) {
          debugPrint("Error: $error \n StackTrace: $stackTrace");
        }
        return Failure.handleError(error);
      },
    );
  }

  TaskEither<Failure, bool> setupSecurityQuestions({
    required List<AnswerModel> answers,
  }) {
    return TaskEither.tryCatch(
      () async {
        return await _datasource.setupSecurityQuestions(answers);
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
    required String password,
    required String passwordConfirmation,
    required List<AnswerModel> answers,
  }) {
    return TaskEither.tryCatch(
      () async {
        return await _datasource.answerUserSecurityQuestions(
          username,
          password,
          passwordConfirmation,
          answers,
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
