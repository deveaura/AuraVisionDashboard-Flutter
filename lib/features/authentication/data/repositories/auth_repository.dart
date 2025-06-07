import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/utilities/failure.dart';
import '../datasources/auth_datasource.dart';
import '../models/login/login_model.dart';

class AuthRepository {
  final _datasource = AuthDatasource();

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
}
