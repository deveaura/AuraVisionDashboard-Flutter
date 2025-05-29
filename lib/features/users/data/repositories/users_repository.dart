import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/utilities/failure.dart';
import '../enums/user_role_enum.dart';
import '../datasources/users_datasource.dart';
import '../models/users_model.dart';

class UsersRepository {
  final _datasource = UsersDatasource();

  TaskEither<Failure, UsersModel> getUsers({
    String? nextUrl,
    UserRole? role,
    int? campusAreaId,
    String? search,
  }) {
    return TaskEither.tryCatch(
      () async {
        return await _datasource.getUsers(nextUrl, role, campusAreaId, search);
      },
      (error, stackTrace) {
        if (error is! DioException) {
          debugPrint("Error: $error \n StackTrace: $stackTrace");
        }
        return Failure.handleError(error);
      },
    );
  }

  TaskEither<Failure, bool> resetUserPassword({
    required int userId,
    required String password,
    required String passwordConfirmation,
  }) {
    return TaskEither.tryCatch(
      () async {
        return await _datasource.resetUserPassword(
          userId,
          password,
          passwordConfirmation,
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

  TaskEither<Failure, bool> updateUserStatus({
    required int userId,
    required bool isActive,
  }) {
    return TaskEither.tryCatch(
      () async {
        return await _datasource.updateUserStatus(userId, isActive);
      },
      (error, stackTrace) {
        if (error is! DioException) {
          debugPrint("Error: $error \n StackTrace: $stackTrace");
        }
        return Failure.handleError(error);
      },
    );
  }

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
}
