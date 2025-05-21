import 'dart:convert';

import '../../../core/constants/api_urls.dart';
import '../../../core/services/api_service.dart';
import '../../../core/utilities/globals.dart';

class SharedDatasource {
  Future<dynamic> authorizePusher(
    String socketId,
    String channelName,
    dynamic options,
  ) async {
    final response = await ApiService.post(
      url: ApiUrls.authorizePusher,
      authToken: (await getAuthTokens()).accessToken,
      data: jsonEncode({"socket_id": socketId, "channel_name": channelName}),
    );
    return response.data;
  }
}
