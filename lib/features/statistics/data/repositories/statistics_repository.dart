import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/utilities/failure.dart';
import '../datasources/statistics_datasource.dart';
import '../models/statistics_model.dart';

class StatisticsRepository {
  final _datasource = StatisticsDatasource();

  TaskEither<Failure, StatisticsModel> getStatistics() {
    return TaskEither.tryCatch(
      () async {
        return await _datasource.getStatistics();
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
