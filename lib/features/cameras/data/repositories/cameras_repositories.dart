import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/utilities/failure.dart';
import '../datasources/cameras_datasource.dart';
import '../models/camera_model.dart';
import '../models/cameras_by_campus_model.dart';

class CamerasRepository {
  final _datasource = CamerasDatasource();

  TaskEither<Failure, CamerasByCampusModel> getCameras({
    required int campusAreaId,
    String? nextUrl,
    String? search,
    int? floor,
  }) {
    return TaskEither.tryCatch(
      () async {
        return await _datasource.getCameras(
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
    required String floor,
    required String description,
    required Uint8List image,
  }) {
    return TaskEither.tryCatch(
      () async {
        return await _datasource.addCamera(
          campusAreaId,
          ip,
          port,
          floor,
          description,
          image,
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

  TaskEither<Failure, CameraModel> updateCamera({required CameraModel camera}) {
    return TaskEither.tryCatch(
      () async {
        return await _datasource.updateCamera(camera);
      },
      (error, stackTrace) {
        if (error is! DioException) {
          debugPrint("Error: $error \n StackTrace: $stackTrace");
        }
        return Failure.handleError(error);
      },
    );
  }

  TaskEither<Failure, CameraModel> updateCameraImage({
    required CameraModel camera,
    required Uint8List image,
  }) {
    return TaskEither.tryCatch(
      () async {
        return await _datasource.updateCameraImage(camera, image);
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
}
