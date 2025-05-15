import 'package:dio/dio.dart';

import '../../../../core/constants/api_urls.dart';
import '../../../../core/services/api_service.dart';
import '../../../../core/utilities/globals.dart';
import '../../../../shared/data/models/tokens_model.dart';
import '../models/campus_areas_model.dart';

class CampusAreasDatasource {
  Future<CampusAreasModel> getCampusAreas() async {
    final result = await ApiService.get(
      url: ApiUrls.campusArea,
      authToken: getIt.get<TokensModel>().accessToken,
    );
    return CampusAreasModel.fromMap(result.data);
  }

  Future<CampusAreaModel> addCampusArea(
    String name,
    String description,
    int floors,
  ) async {
    final result = await ApiService.post(
      url: ApiUrls.campusArea,
      authToken: getIt.get<TokensModel>().accessToken,
      data: FormData.fromMap({
        "name": name,
        "description": description,
        "floors": floors,
      }),
    );
    return CampusAreaModel.fromMap(result.data['data']);
  }

  Future<void> updateCampusArea(CampusAreaModel campusArea) async {
    await ApiService.put(
      url: '${ApiUrls.campusArea}/${campusArea.id}',
      authToken: getIt.get<TokensModel>().accessToken,
      data: {
        "name": campusArea.name,
        "description": campusArea.description,
        "floors": campusArea.floors,
      },
    );
  }

  Future<void> deleteCampusArea(int id) async {
    await ApiService.delete(
      url: '${ApiUrls.campusArea}/$id',
      authToken: getIt.get<TokensModel>().accessToken,
    );
  }
}
