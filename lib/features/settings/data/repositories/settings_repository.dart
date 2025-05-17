import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/utilities/failure.dart';
import '../datasources/settings_datasource.dart';

class SettingsRepository {
  final _datasource = SettingsDatasource();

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

  TaskEither<Failure, bool> changePassword({
    required String password,
    required String passwordConfirmation,
  }) {
    return TaskEither.tryCatch(
      () async {
        return await _datasource.changePassword(password, passwordConfirmation);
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
