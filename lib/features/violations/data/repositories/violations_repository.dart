import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/utilities/failure.dart';
import '../datasources/violations_datasource.dart';
import '../models/violation_model.dart';
import '../models/violations_model.dart';

class ViolationsRepository {
  final _datasource = ViolationsDatasource();

  TaskEither<Failure, ViolationsModel> getViolations({
    required String? nextUrl,
    required String? search,
    required String? status,
    required int? violationTypeId,
    required int? campusAreaId,
    required String? time,
  }) {
    return TaskEither.tryCatch(
      () async {
        return await _datasource.getViolations(
          nextUrl,
          search,
          status,
          violationTypeId,
          campusAreaId,
          time,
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
