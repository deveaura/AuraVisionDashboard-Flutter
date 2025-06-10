import '../../../../core/constants/api_urls.dart';
import '../../../../core/services/api_service.dart';
import '../../../../core/utilities/globals.dart';
import '../models/logs_model.dart';

class LogsDatasource {
  Future<LogsModel> getLogs([
    /// If not null, this URL is used instead of the default one
    String? nextUrl,

    /// Search for a specific security agent username to get the get logs related to them
    String? search,

    /// Can be "login", "logout", "violation updated", etc.
    String? event,

    /// Filter violations passed on a specific time period ("today", "week", "month")
    String? time,
  ]) async {
    final result = await ApiService.get(
      url: nextUrl ?? ApiUrls.logs,
      authToken: (await getAuthTokens()).accessToken,
      queryParameters: {
        if (search != null && search.isNotEmpty) "search": search,
        if (event != null && event.isNotEmpty) "event": event,
        if (time != null) "time": time,
        "per_page": 20,
      },
    );
    return LogsModel.fromMap(result.data['data']);
  }
}
