import 'package:dio/dio.dart';

import '../../../../core/constants/api_urls.dart';
import '../../../../core/services/api_service.dart';
import '../../../../core/utilities/globals.dart';
import '../models/campus_area_model.dart';
import '../models/campus_areas_model.dart';

class CampusAreasDatasource {
  Future<CampusAreasModel> getCampusAreas() async {
    final result = await ApiService.get(
      url: ApiUrls.campusArea,
      authToken: (await getAuthTokens()).accessToken,
    );
    return CampusAreasModel.fromMap(result.data);
  }

  Future<CampusAreaModel> addCampusArea(
    String name,
    String description,
    String floors,
  ) async {
    final result = await ApiService.post(
      url: ApiUrls.campusArea,
      authToken: (await getAuthTokens()).accessToken,
      data: FormData.fromMap({
        "name": name,
        "description": description,
        "floors": floors,
      }),
    );
    return CampusAreaModel.fromMap(result.data['data']);
  }

  Future<CampusAreaModel> updateCampusArea(CampusAreaModel campusArea) async {
    final result = await ApiService.put(
      url: '${ApiUrls.campusArea}/${campusArea.id}',
      authToken: (await getAuthTokens()).accessToken,
      data: {
        "name": campusArea.name,
        "description": campusArea.description,
        "floors": campusArea.floors,
      },
    );
    return CampusAreaModel.fromMap(result.data['data']);
  }

  Future<void> deleteCampusArea(int id) async {
    await ApiService.delete(
      url: '${ApiUrls.campusArea}/$id',
      authToken: (await getAuthTokens()).accessToken,
    );
  }

  Future<bool> sendCampusNotification(
    int campusAreaId,
    String title,
    String message,
  ) async {
    final result = await ApiService.post(
      url: ApiUrls.sendCampusNotifications,
      authToken: (await getAuthTokens()).accessToken,
      data: {
        "campus_area_id": campusAreaId,
        "title": title,
        "message": message,
      },
    );
    return result.data['success'];
  }
}
