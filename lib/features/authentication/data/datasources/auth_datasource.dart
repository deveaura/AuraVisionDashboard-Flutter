import 'package:dio/dio.dart';

import '../../../../core/constants/api_urls.dart';
import '../../../../core/services/api_service.dart';
import '../models/splash_screen/refresh_token_model.dart';
import '../models/splash_screen/server_up_model.dart';
import '../models/login/login_model.dart';

class AuthDatasource {
  Future<ServerUpModel> serverUp() async {
    final result = await ApiService.get(url: ApiUrls.serverUp);
    return ServerUpModel.fromMap(result.data);
  }

  Future<LoginModel> login(String username, String password) async {
    final result = await ApiService.post(
      url: ApiUrls.login,
      headers: {"X-Platform": "web"},
      data: FormData.fromMap({
        "username": username,
        "password": password,
        "remember_me": 1,
      }),
    );
    return LoginModel.fromMap(result.data);
  }

  Future<RefreshTokenModel> refreshTokens(String currentRefreshToken) async {
    final result = await ApiService.post(
      url: ApiUrls.refreshToken,
      authToken: currentRefreshToken,
    );
    return RefreshTokenModel.fromMap(result.data);
  }
}
