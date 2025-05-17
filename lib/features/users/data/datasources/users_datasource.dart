import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../../../../core/constants/api_urls.dart';
import '../../../../core/services/api_service.dart';
import '../../../../core/utilities/globals.dart';
import '../models/user_model.dart';
import '../models/users_model.dart';

class UsersDatasource {
  Future<UserModel> getCurrentUser() async {
    final result = await ApiService.get(
      url: ApiUrls.userProfile,
      authToken: (await getAuthTokens()).accessToken,
    );
    return UserModel.fromMap(result.data['data']);
  }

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

  Future<UsersModel> getUsers() async {
    final result = await ApiService.get(
      url: ApiUrls.users,
      authToken: (await getAuthTokens()).accessToken,
    );
    return UsersModel.fromMap(result.data['data']);
  }

  Future<bool> resetUserPassword(
    int userId,
    String password,
    String passwordConfirmation,
  ) async {
    final result = await ApiService.patch(
      url: ApiUrls.resetUserPassword(userId),
      authToken: (await getAuthTokens()).accessToken,
      data: {
        "password": password,
        "password_confirmation": passwordConfirmation,
      },
    );
    return result.data['success'];
  }

  Future<bool> updateUserStatus(int userId, bool isActive) async {
    final result = await ApiService.post(
      url: ApiUrls.updateUserStatus(userId),
      authToken: (await getAuthTokens()).accessToken,
      data: {"status": (isActive) ? "enabled" : "disabled"},
    );
    return result.data['success'];
  }
}
