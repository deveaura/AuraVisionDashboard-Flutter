import '../../../../core/constants/api_urls.dart';
import '../../../../core/services/api_service.dart';
import '../../../../core/utilities/globals.dart';
import '../models/violation_model.dart';
import '../models/violations_model.dart';

class ViolationsDatasource {
  Future<ViolationsModel> getViolations(
    String? status,
    int? violationTypeId,
    int? campusAreaId,
    String? time,
  ) async {
    final result = await ApiService.get(
      url: ApiUrls.violations,
      authToken: (await getAuthTokens()).accessToken,
      queryParameters: {
        if (status != null) "status": status,
        if (violationTypeId != null) "violation_type_id": violationTypeId,
        if (campusAreaId != null) "campus_area_id": campusAreaId,
        if (time != null) "time": time,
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
