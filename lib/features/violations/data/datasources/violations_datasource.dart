import '../../../../core/constants/api_urls.dart';
import '../../../../core/services/api_service.dart';
import '../../../../core/utilities/globals.dart';
import '../../../../shared/data/models/tokens_model.dart';
import '../../../../shared/data/models/violation_model.dart';

class ViolationsDatasource {
  Future<ViolationModel> getViolation(int id) async {
    final result = await ApiService.get(
      url: "${ApiUrls.violations}/$id",
      authToken: getIt.get<TokensModel>().accessToken,
    );
    return ViolationModel.fromMap(result.data['data']);
  }
}
