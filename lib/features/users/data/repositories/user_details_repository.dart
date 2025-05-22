import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/utilities/failure.dart';
import '../datasources/user_details_datasource.dart';
import '../models/user_model.dart';

class UserDetailsRepository {
  final _datasource = UserDetailsDatasource();

  TaskEither<Failure, UserModel> getUser({required int id}) {
    return TaskEither.tryCatch(
      () async {
        return await _datasource.getUser(id);
      },
      (error, stackTrace) {
        if (error is! DioException) {
          debugPrint("Error: $error \n StackTrace: $stackTrace");
        }
        return Failure.handleError(error);
      },
    );
  }

  TaskEither<Failure, UserModel> addUser({
    required int roleId,
    required int campusAreaId,
    required String username,
    required String password,
    required String passwordConfirmation,
    required String firstName,
    required String lastName,
    required String phoneNumber,
    required String address,
    required String jobTitle,
    required Uint8List image,
  }) {
    return TaskEither.tryCatch(
      () async {
        return await _datasource.addUser(
          roleId,
          campusAreaId,
          username,
          password,
          passwordConfirmation,
          firstName,
          lastName,
          phoneNumber,
          address,
          jobTitle,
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

  TaskEither<Failure, UserModel> updateUser({
    required int userId,
    required String username,
    required int campusAreaId,
    required String firstName,
    required String lastName,
    required String phoneNumber,
    required String address,
    required String jobTitle,
  }) {
    return TaskEither.tryCatch(
      () async {
        return await _datasource.updateUser(
          userId,
          username,
          campusAreaId,
          firstName,
          lastName,
          phoneNumber,
          address,
          jobTitle,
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

  TaskEither<Failure, String> updateProfileImage({
    required int userId,
    required Uint8List image,
  }) {
    return TaskEither.tryCatch(
      () async {
        return await _datasource.updateProfileImage(userId, image);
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
