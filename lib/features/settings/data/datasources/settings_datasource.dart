import '../../../../core/constants/api_urls.dart';
import '../../../../core/services/api_service.dart';
import '../../../../core/utilities/globals.dart';

class SettingsDatasource {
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
}
