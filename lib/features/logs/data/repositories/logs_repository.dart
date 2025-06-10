import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/utilities/failure.dart';
import '../datasources/logs_datasource.dart';
import '../models/logs_model.dart';

class LogsRepository {
  final _datasource = LogsDatasource();
  TaskEither<Failure, LogsModel> getLogs({
    required String? nextUrl,
    required String? search,
    required String? event,
    required String? time,
  }) {
    return TaskEither.tryCatch(
      () async {
        return await _datasource.getLogs(nextUrl, search, event, time);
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
