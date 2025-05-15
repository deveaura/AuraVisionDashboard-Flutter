import '../../../../core/constants/api_urls.dart';
import '../../../../core/services/api_service.dart';
import '../../../../core/utilities/globals.dart';
import '../../../../shared/data/models/tokens_model.dart';
import '../models/camera_model.dart';
import '../models/cameras_by_campus_model.dart';

class CamerasDatasource {
  Future<CameraModel> getCamera(int id) async {
    final result = await ApiService.get(
      url: "${ApiUrls.cameras}/$id",
      authToken: getIt.get<TokensModel>().accessToken,
    );
    return CameraModel.fromMap(result.data['data']);
  }

  Future<CameraModel> addCamera(
    int campusAreaId,
    String ip,
    String port,
    int floor,
    String description,
  ) async {
    final result = await ApiService.post(
      url: ApiUrls.cameras,
      authToken: getIt.get<TokensModel>().accessToken,
      data: {
        "campus_area_id": campusAreaId,
        "ip": ip,
        "port": port,
        "floor": floor,
        "description": description,
      },
    );
    return CameraModel.fromMap(result.data['data']);
  }

  Future<bool> deleteCamera(int id) async {
    final result = await ApiService.delete(
      url: "${ApiUrls.cameras}/$id",
      authToken: getIt.get<TokensModel>().accessToken,
    );
    return result.data['success'] as bool;
  }

  Future<CameraModel> updateCamera(
    int id,
    int campusAreaId,
    String ip,
    String port,
    int floor,
    String description,
  ) async {
    final result = await ApiService.put(
      url: '${ApiUrls.cameras}/$id',
      authToken: getIt.get<TokensModel>().accessToken,
      data: {
        "campus_area_id": campusAreaId,
        "ip": ip,
        "port": port,
        "floor": floor,
        "description": description,
      },
    );
    return CameraModel.fromMap(result.data['data']);
  }

  Future<CamerasByCampusModel> getCamerasByCampus(
    int campusAreaId, [
    String? nextUrl,
    String? search,
    int? floor,
  ]) async {
    final result = await ApiService.get(
      url: nextUrl ?? '${ApiUrls.camerasByCampus}/$campusAreaId',
      authToken: getIt.get<TokensModel>().accessToken,
      queryParameters: {
        if (floor != null) "floor": floor,
        if (search != null) "search": search,
      },
    );
    return CamerasByCampusModel.fromMap(result.data['data']);
  }
}
