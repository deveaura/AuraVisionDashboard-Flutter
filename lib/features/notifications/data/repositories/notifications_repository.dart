import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/utilities/failure.dart';
import '../datasources/notifications_datasource.dart';

class NotificationsRepository {
  final _datasource = NotificationsDatasource();

  TaskEither<Failure, bool> sendPersonalNotification({
    required int userId,
    required String title,
    required String message,
  }) {
    return TaskEither.tryCatch(
      () async {
        return await _datasource.sendPersonalNotification(
          userId,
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
