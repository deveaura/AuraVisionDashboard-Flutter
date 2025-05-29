import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/utilities/failure.dart';
import '../models/campus_area_model.dart';
import '../datasources/campus_areas_datasource.dart';
import '../models/campus_areas_model.dart';

class CampusAreasRepository {
  final _datasource = CampusAreasDatasource();

  TaskEither<Failure, CampusAreasModel> getCampusAreas() {
    return TaskEither.tryCatch(
      () async {
        return await _datasource.getCampusAreas();
      },
      (error, stackTrace) {
        if (error is! DioException) {
          debugPrint("Error: $error \n StackTrace: $stackTrace");
        }
        return Failure.handleError(error);
      },
    );
  }

  TaskEither<Failure, CampusAreaModel> addCampusArea({
    required String name,
    required String description,
    required String floors,
  }) {
    return TaskEither.tryCatch(
      () async {
        return await _datasource.addCampusArea(name, description, floors);
      },
      (error, stackTrace) {
        if (error is! DioException) {
          debugPrint("Error: $error \n StackTrace: $stackTrace");
        }
        return Failure.handleError(error);
      },
    );
  }

  TaskEither<Failure, CampusAreaModel> updateCampusArea({
    required CampusAreaModel campusArea,
  }) {
    return TaskEither.tryCatch(
      () async {
        return await _datasource.updateCampusArea(campusArea);
      },
      (error, stackTrace) {
        if (error is! DioException) {
          debugPrint("Error: $error \n StackTrace: $stackTrace");
        }
        return Failure.handleError(error);
      },
    );
  }

  TaskEither<Failure, void> deleteCampusArea(int id) {
    return TaskEither.tryCatch(
      () async {
        return await _datasource.deleteCampusArea(id);
      },
      (error, stackTrace) {
        if (error is! DioException) {
          debugPrint("Error: $error \n StackTrace: $stackTrace");
        }
        return Failure.handleError(error);
      },
    );
  }

  TaskEither<Failure, bool> sendCampusNotification({
    required int campusAreaId,
    required String title,
    required String message,
  }) {
    return TaskEither.tryCatch(
      () async {
        return await _datasource.sendCampusNotification(
          campusAreaId,
          title,
          message,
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
