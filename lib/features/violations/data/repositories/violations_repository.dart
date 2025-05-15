import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/utilities/failure.dart';
import '../../../../shared/data/models/violation_model.dart';
import '../datasources/violations_datasource.dart';

class ViolationsRepository {
  final _datasource = ViolationsDatasource();

  TaskEither<Failure, ViolationModel> getViolation({required int id}) {
    return TaskEither.tryCatch(
      () async {
        return await _datasource.getViolation(id);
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
