import '../../../../core/constants/api_urls.dart';
import '../../../../core/services/api_service.dart';
import '../../../../core/utilities/globals.dart';
import '../models/violation_model.dart';
import '../models/violations_model.dart';

class ViolationsDatasource {
  Future<ViolationsModel> getViolations(
    /// If not null, this URL is used instead of the default one
    String? nextUrl,

    /// Search for a specific student ID or Security Agent username to get the
    /// get processed violations related to them
    String? search,

    /// Can either be "pending", "confirmed", or "disclaimed"
    String? status,

    /// Get violations from a specific type
    int? violationTypeId,

    /// Get violations committed in a specific campus area
    int? campusAreaId,

    /// Filter violations passed on a specific time period ("today", "week", "month")
    String? time,
  ) async {
    final result = await ApiService.get(
      url: nextUrl ?? ApiUrls.violations,
      authToken: (await getAuthTokens()).accessToken,
      queryParameters: {
        if (search != null) "search": search,
        if (status != null) "status": status,
        if (violationTypeId != null) "violation_type_id": violationTypeId,
        if (campusAreaId != null) "campus_area_id": campusAreaId,
        if (time != null) "time": time,
        "per_page": 20,
      },
    );
    return ViolationsModel.fromMap(result.data['data']);
  }

  Future<ViolationModel> getViolation(int id) async {
    final result = await ApiService.get(
      url: ApiUrls.violationByID(id),
      authToken: (await getAuthTokens()).accessToken,
    );
    return ViolationModel.fromMap(result.data['data']);
  }
}
