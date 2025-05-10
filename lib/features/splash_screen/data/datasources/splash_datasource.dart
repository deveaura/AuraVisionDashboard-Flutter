import '../../../../core/constants/api_urls.dart';
import '../../../../core/services/api_service.dart';
import '../models/refresh_token_model.dart';
import '../models/server_up_model.dart';

class SplashDatasource {
  Future<RefreshTokenModel> refreshTokens(String currentRefreshToken) async {
    final result = await ApiService.post(
      url: ApiUrls.refreshToken,
      authToken: currentRefreshToken,
    );
    return RefreshTokenModel.fromMap(result.data);
  }

  Future<ServerUpModel> serverUp() async {
    final result = await ApiService.get(url: ApiUrls.serverUp);
    return ServerUpModel.fromMap(result.data);
  }
}
