import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/utilities/failure.dart';
import '../datasources/auth_datasource.dart';
import '../models/login/login_model.dart';
import '../models/splash_screen/refresh_token_model.dart';
import '../models/splash_screen/server_up_model.dart';

class AuthRepository {
  final _datasource = AuthDatasource();

  TaskEither<Failure, ServerUpModel> serverUp() {
    return TaskEither.tryCatch(
      () async {
        return await _datasource.serverUp();
      },
      (error, stackTrace) {
        if (error is! DioException) {
          debugPrint("Error: $error \n StackTrace: $stackTrace");
        }
        return Failure.handleError(error);
      },
    );
  }

  TaskEither<Failure, LoginModel> login({
    required String username,
    required String password,
  }) {
    return TaskEither.tryCatch(
      () async {
        return await _datasource.login(username, password);
      },
      (error, stackTrace) {
        if (error is! DioException) {
          debugPrint("Error: $error \n StackTrace: $stackTrace");
        }
        return Failure.handleError(error);
      },
    );
  }

  TaskEither<Failure, RefreshTokenModel> refreshTokens({
    required String currentRefreshToken,
  }) {
    return TaskEither.tryCatch(
      () async {
        return await _datasource.refreshTokens(currentRefreshToken);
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
