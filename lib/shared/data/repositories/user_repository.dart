import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:fpdart/fpdart.dart';

import '../../../core/utilities/failure.dart';
import '../../../features/users/data/models/user_model.dart';
import '../datasources/user_datasource.dart';

class UserRepository {
  final _datasource = UserDatasource();

  TaskEither<Failure, UserModel> getCurrentUser() {
    return TaskEither.tryCatch(
      () async {
        return await _datasource.getCurrentUser();
      },
      (error, stackTrace) {
        if (error is! DioException) {
          debugPrint("Error: $error \n StackTrace: $stackTrace");
        }
        return Failure.handleError(error);
      },
    );
  }

  TaskEither<Failure, void> logout() {
    return TaskEither.tryCatch(
      () async {
        return await _datasource.logout();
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
