import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/utilities/failure.dart';
import '../datasources/splash_datasource.dart';
import '../models/refresh_token_model.dart';
import '../models/server_up_model.dart';

class SplashRepository {
  final _datasource = SplashDatasource();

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
}
