import '../../../../core/constants/api_urls.dart';
import '../../../../core/services/api_service.dart';
import '../../../../core/utilities/globals.dart';
import '../models/statistics_model.dart';

class StatisticsDatasource {
  Future<StatisticsModel> getStatistics() async {
    final result = await ApiService.get(
      url: ApiUrls.statistics,
      authToken: (await getAuthTokens()).accessToken,
    );
    return StatisticsModel.fromMap(result.data['data']);
  }
}
