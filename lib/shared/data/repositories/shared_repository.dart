import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:fpdart/fpdart.dart';

import '../../../core/utilities/failure.dart';
import '../datasources/shared_datasource.dart';

class SharedRepository {
  final _datasource = SharedDatasource();

  TaskEither<Failure, dynamic> authorizePusher({
    required String socketId,
    required String channelName,
    required dynamic options,
  }) {
    return TaskEither.tryCatch(
      () async {
        return await _datasource.authorizePusher(
          socketId,
          channelName,
          options,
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
