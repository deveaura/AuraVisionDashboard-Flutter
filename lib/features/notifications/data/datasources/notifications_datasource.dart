import '../../../../core/constants/api_urls.dart';
import '../../../../core/services/api_service.dart';
import '../../../../core/utilities/globals.dart';
import '../../../../shared/data/models/tokens_model.dart';

class NotificationsDatasource {
  Future<bool> sendPersonalNotification(
    int userId,
    String title,
    String message,
  ) async {
    final result = await ApiService.post(
      url: ApiUrls.sendPersonalNotifications,
      authToken: getIt.get<TokensModel>().accessToken,
      data: {"user_id": userId, "title": title, "message": message},
    );
    return result.data['success'] as bool;
  }

  Future<bool> sendCampusNotification(
    int campusAreaId,
    String title,
    String message,
  ) async {
    final result = await ApiService.post(
      url: ApiUrls.sendCampusNotifications,
      authToken: getIt.get<TokensModel>().accessToken,
      data: {
        "campus_area_id": campusAreaId,
        "title": title,
        "message": message,
      },
    );
    return result.data['success'] as bool;
  }
}
