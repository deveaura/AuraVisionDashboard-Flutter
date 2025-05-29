import '../../../../core/constants/api_urls.dart';
import '../../../../core/services/api_service.dart';
import '../../../../core/utilities/globals.dart';
import '../enums/user_role_enum.dart';
import '../models/users_model.dart';

class UsersDatasource {
  Future<UsersModel> getUsers([
    String? nextUrl,
    UserRole? role,
    int? campusAreaId,
    String? search,
  ]) async {
    final result = await ApiService.get(
      url: nextUrl ?? ApiUrls.users,
      authToken: (await getAuthTokens()).accessToken,
      queryParameters: {
        if (role != null) "role_id": role.id,
        if (campusAreaId != null) "campus_area_id": campusAreaId,
        if (search != null) "search": search,
      },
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
    final result = await ApiService.patch(
      url: ApiUrls.updateUserStatus(userId),
      authToken: (await getAuthTokens()).accessToken,
      data: {"status": (isActive) ? "enabled" : "disabled"},
    );
    return result.data['success'];
  }

  Future<bool> sendPersonalNotification(
    int userId,
    String title,
    String message,
  ) async {
    final result = await ApiService.post(
      url: ApiUrls.sendPersonalNotifications,
      authToken: (await getAuthTokens()).accessToken,
      data: {"user_id": userId, "title": title, "message": message},
    );
    return result.data['success'];
  }
}
