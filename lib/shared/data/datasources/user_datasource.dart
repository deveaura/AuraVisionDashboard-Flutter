import '../../../core/constants/api_urls.dart';
import '../../../core/services/api_service.dart';
import '../../../core/utilities/globals.dart';
import '../../../features/users/data/models/user_model.dart';

class UserDatasource {
  Future<UserModel> getCurrentUser() async {
    final result = await ApiService.get(
      url: ApiUrls.userProfile,
      authToken: (await getAuthTokens()).accessToken,
    );
    return UserModel.fromMap(result.data['data']);
  }

  Future<void> logout() async {
    await ApiService.post(
      url: ApiUrls.logout,
      authToken: (await getAuthTokens()).accessToken,
    );
  }
}
