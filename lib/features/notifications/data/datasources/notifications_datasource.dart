import '../../../../core/constants/api_urls.dart';
import '../../../../core/services/api_service.dart';
import '../../../../core/utilities/globals.dart';

class NotificationsDatasource {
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

  Future<bool> sendCampusNotification(
    int campusAreaId,
    String title,
    String message,
  ) async {
    final result = await ApiService.post(
      url: ApiUrls.sendCampusNotifications,
      authToken: (await getAuthTokens()).accessToken,
      data: {
        "campus_area_id": campusAreaId,
        "title": title,
        "message": message,
      },
    );
    return result.data['success'];
  }
}
