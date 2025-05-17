import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../../../../core/constants/api_urls.dart';
import '../../../../core/services/api_service.dart';
import '../../../../core/utilities/globals.dart';
import '../../../../shared/data/models/tokens_model.dart';
import '../models/camera_model.dart';
import '../models/cameras_by_campus_model.dart';

class CamerasDatasource {
  Future<CamerasByCampusModel> getCameras(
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

  Future<CameraModel> getCamera(int id) async {
    final result = await ApiService.get(
      url: "${ApiUrls.cameras}/$id",
      authToken: (await getAuthTokens()).accessToken,
    );
    return CameraModel.fromMap(result.data['data']);
  }

  Future<CameraModel> addCamera(
    int campusAreaId,
    String ip,
    String port,
    int floor,
    String description,
    Uint8List image,
  ) async {
    final result = await ApiService.post(
      url: ApiUrls.cameras,
      authToken: (await getAuthTokens()).accessToken,
      data: {
        "campus_area_id": campusAreaId,
        "ip": ip,
        "port": port,
        "floor": floor,
        "description": description,
        "image": 'data:image/jpeg;base64,${base64Encode(image)}',
      },
    );
    return CameraModel.fromMap(result.data['data']);
  }

  Future<CameraModel> updateCamera(CameraModel camera) async {
    final result = await ApiService.put(
      url: '${ApiUrls.cameras}/${camera.id}',
      authToken: (await getAuthTokens()).accessToken,
      data: {
        "campus_area_id": camera.campusAreaId,
        "ip": camera.ip,
        "port": camera.port,
        "floor": camera.floor,
        "description": camera.description,
      },
    );
    return CameraModel.fromMap(result.data['data']);
  }

  /// Returns the URL of the updated image
  Future<CameraModel> updateCameraImage(
    CameraModel camera,
    Uint8List image,
  ) async {
    final result = await ApiService.post(
      url: "${ApiUrls.cameras}/${camera.id}/image",
      authToken: (await getAuthTokens()).accessToken,
      data: {"image": 'data:image/jpeg;base64,${base64Encode(image)}'},
    );
    return camera.copyWith(imageUrl: result.data['url']);
  }

  Future<bool> deleteCamera(int id) async {
    final result = await ApiService.delete(
      url: "${ApiUrls.cameras}/$id",
      authToken: (await getAuthTokens()).accessToken,
    );
    return result.data['success'] as bool;
  }
}
