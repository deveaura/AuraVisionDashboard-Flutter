Okay. Now, let's start with the "user details" feature. Here is the "data" layer code for this feature:

"lib/features/users/data/datasources/users_details_datasource.dart":
```
import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../../../../core/constants/api_urls.dart';
import '../../../../core/services/api_service.dart';
import '../../../../core/utilities/globals.dart';
import '../models/user_model.dart';

class UserDetailsDatasource {
  Future<UserModel> getUser(int id) async {
    final result = await ApiService.get(
      url: '${ApiUrls.userProfile}/$id',
      authToken: (await getAuthTokens()).accessToken,
    );
    return UserModel.fromMap(result.data['data']);
  }

  Future<UserModel> addUser(
    int roleId,
    int campusAreaId,
    String username,
    String password,
    String passwordConfirmation,
    String firstName,
    String lastName,
    String phoneNumber,
    String address,
    String jobTitle,
    Uint8List image,
  ) async {
    final result = await ApiService.post(
      url: ApiUrls.users,
      authToken: (await getAuthTokens()).accessToken,
      data: {
        "role_id": roleId,
        "campus_area_id": campusAreaId,
        "username": username,
        "password": password,
        "password_confirmation": passwordConfirmation,
        "first_name": firstName,
        "last_name": lastName,
        "phone_number": phoneNumber,
        "address": address,
        "job_title": jobTitle,
        "image": 'data:image/jpeg;base64,${base64Encode(image)}',
      },
    );
    return UserModel.fromMap(result.data);
  }

  Future<bool> updateUser(
    int userId,
    String username,
    int campusAreaId,
    String firstName,
    String lastName,
    String phoneNumber,
    String address,
    String jobTitle,
  ) async {
    final result = await ApiService.put(
      url: '${ApiUrls.userProfile}/$userId',
      authToken: (await getAuthTokens()).accessToken,
      data: {
        "username": username,
        "campus_area_id": campusAreaId,
        "first_name": firstName,
        "last_name": lastName,
        "phone_number": phoneNumber,
        "address": address,
        "job_title": jobTitle,
      },
    );
    return result.data['success'];
  }

  Future<String> updateProfileImage(int userId, Uint8List image) async {
    final result = await ApiService.post(
      url: ApiUrls.updateProfileImage(userId),
      authToken: (await getAuthTokens()).accessToken,
      data: {"image": 'data:image/jpeg;base64,${base64Encode(image)}'},
    );
    return result.data['data']['url'];
  }
}

```

"lib/features/users/data/repositories/users_details_repository.dart":
```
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

  TaskEither<Failure, bool> updateUser({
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

```


First, generate the code for `UserDetailsCubit` and `UserDetailsState`, and after I confirm your output. I will tell you to generate the `UsersDetailsPage` code