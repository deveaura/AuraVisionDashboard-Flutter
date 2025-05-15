import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/utilities/failure.dart';
import '../datasources/cameras_datasource.dart';
import '../models/camera_model.dart';
import '../models/cameras_by_campus_model.dart';

class CamerasRepository {
  final _datasource = CamerasDatasource();

  TaskEither<Failure, CameraModel> getCamera({required int id}) {
    return TaskEither.tryCatch(
      () async {
        return await _datasource.getCamera(id);
      },
      (error, stackTrace) {
        if (error is! DioException) {
          debugPrint("Error: $error \n StackTrace: $stackTrace");
        }
        return Failure.handleError(error);
      },
    );
  }

  TaskEither<Failure, CameraModel> addCamera({
    required int campusAreaId,
    required String ip,
    required String port,
    required int floor,
    required String description,
  }) {
    return TaskEither.tryCatch(
      () async {
        return await _datasource.addCamera(
          campusAreaId,
          ip,
          port,
          floor,
          description,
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

  TaskEither<Failure, bool> deleteCamera({required int id}) {
    return TaskEither.tryCatch(
      () async {
        return await _datasource.deleteCamera(id);
      },
      (error, stackTrace) {
        if (error is! DioException) {
          debugPrint("Error: $error \n StackTrace: $stackTrace");
        }
        return Failure.handleError(error);
      },
    );
  }

  TaskEither<Failure, CameraModel> updateCamera({
    required int cameraId,
    required int campusAreaId,
    required String ip,
    required String port,
    required int floor,
    required String description,
  }) {
    return TaskEither.tryCatch(
      () async {
        return await _datasource.updateCamera(
          cameraId,
          campusAreaId,
          ip,
          port,
          floor,
          description,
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

  TaskEither<Failure, CamerasByCampusModel> getCamerasByCampus({
    required int campusAreaId,
    String? nextUrl,
    String? search,
    int? floor,
  }) {
    return TaskEither.tryCatch(
      () async {
        return await _datasource.getCamerasByCampus(
          campusAreaId,
          nextUrl,
          search,
          floor,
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
