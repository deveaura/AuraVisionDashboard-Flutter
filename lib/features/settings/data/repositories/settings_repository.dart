import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/utilities/failure.dart';
import '../datasources/settings_datasource.dart';

class SettingsRepository {
  final _datasource = SettingsDatasource();

  TaskEither<Failure, bool> resetUserPassword({
    required int userId,
    required String password,
    required String passwordConfirmation,
  }) {
    return TaskEither.tryCatch(
      () async {
        return await _datasource.resetUserPassword(
          userId,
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
