import 'package:dio/dio.dart';

import '../../../../core/constants/api_urls.dart';
import '../../../../core/services/api_service.dart';
import '../models/login/login_model.dart';

class AuthDatasource {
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
}
