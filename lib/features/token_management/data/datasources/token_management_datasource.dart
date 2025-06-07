import '../../../../core/constants/api_urls.dart';
import '../../../../core/services/api_service.dart';
import '../../../../core/utilities/globals.dart';
import '../models/refresh_token_model.dart';
import '../models/server_up_model.dart';

class CheckAuthorizationDatasource {
  Future<ServerUpModel> serverUp() async {
    final result = await ApiService.get(url: ApiUrls.serverUp);
    return ServerUpModel.fromMap(result.data);
  }

  Future<RefreshTokenModel> refreshTokens(String currentRefreshToken) async {
    final result = await ApiService.post(
      url: ApiUrls.refreshToken,
      authToken: currentRefreshToken,
    );
    return RefreshTokenModel.fromMap(result.data);
  }

  Future<bool> checkSecurityQuestions() async {
    final result = await ApiService.get(
      url: ApiUrls.checkSecurityQuestions,
      authToken: (await getAuthTokens()).accessToken,
    );
    return result.data['success'];
  }
}
