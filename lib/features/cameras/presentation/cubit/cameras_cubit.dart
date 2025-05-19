import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../campus_areas/data/models/campus_area_model.dart';
import '../../../campus_areas/data/repositories/campus_area_repositories.dart';
import '../../data/models/camera_model.dart';
import '../../data/models/cameras_by_campus_model.dart';
import '../../data/repositories/cameras_repositories.dart';

part 'cameras_state.dart';

class CamerasCubit extends Cubit<CamerasState> {
  CamerasCubit() : super(const CamerasState()) {
    _init();
  }

  final _repository = CamerasRepository();
  final _campusRepository = CampusAreaRepositories();

  Future<void> _init() async {
    await loadCampusAreas();
  }

  Future<void> loadCampusAreas() async {
    emit(state.copyWith(campusAreasStatus: CampusAreasStatus.loading));
    final result = await _campusRepository.getCampusAreas().run();
    result.fold(
      (failure) {
        emit(
          state.copyWith(
            campusAreasStatus: CampusAreasStatus.error,
            campusAreasMessage: failure.toString(),
          ),
        );
      },
      (model) {
        final firstCampus =
            model.campusAreas.isNotEmpty ? model.campusAreas.first : null;
        emit(
          state.copyWith(
            campusAreasStatus: CampusAreasStatus.loaded,
            campusAreas: model.campusAreas,
            selectedCampusArea: firstCampus,
          ),
        );
        if (firstCampus != null) {
          fetchInitialCameras(firstCampus.id);
        }
      },
    );
  }

  Future<void> fetchInitialCameras(
    int campusAreaId, {
    String? search,
    int? floor,
  }) async {
    emit(
      state.copyWith(
        status: CamerasStatus.loading,
        selectedCampusArea: state.campusAreas.firstWhere(
          (e) => e.id == campusAreaId,
        ),
        searchQuery: search ?? '',
        floorFilter: floor,
        model: null,
        message: null,
      ),
    );

    final result =
        await _repository
            .getCameras(
              campusAreaId: campusAreaId,
              search: search,
              floor: floor,
            )
            .run();

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: CamerasStatus.error,
          message: failure.toString(),
          model: null,
        ),
      ),
      (model) => emit(
        state.copyWith(
          status: CamerasStatus.loaded,
          model: model,
          message: null,
        ),
      ),
    );
  }

  Future<void> fetchNextPage() async {
    if (state.status == CamerasStatus.loadingMore) return;
    if (state.model?.nextPageUrl == null) return;

    emit(state.copyWith(status: CamerasStatus.loadingMore));

    final result =
        await _repository
            .getCameras(
              campusAreaId: state.selectedCampusArea!.id,
              nextUrl: state.model!.nextPageUrl,
              search: state.searchQuery.isEmpty ? null : state.searchQuery,
              floor: state.floorFilter,
            )
            .run();

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: CamerasStatus.error,
          message: failure.toString(),
        ),
      ),
      (nextModel) {
        // Append new cameras to existing list
        final updatedCameras = List<CameraModel>.from(state.model!.cameras)
          ..addAll(nextModel.cameras);

        final updatedModel = nextModel.copyWith(cameras: updatedCameras);

        emit(
          state.copyWith(
            status: CamerasStatus.loaded,
            model: updatedModel,
            message: null,
          ),
        );
      },
    );
  }

  void changeSelectedCampusArea(CampusAreaModel campusArea) {
    fetchInitialCameras(campusArea.id);
  }

  void toggleEditMode() {
    emit(
      state.copyWith(
        status: CamerasStatus.initial,
        isEditMode: !state.isEditMode,
      ),
    );
  }

  Future<void> addCamera({
    required int campusAreaId,
    required String ip,
    required String port,
    required String floor,
    required String description,
    required Uint8List image,
  }) async {
    emit(state.copyWith(status: CamerasStatus.submitting));
    final result =
        await _repository
            .addCamera(
              campusAreaId: campusAreaId,
              ip: ip,
              port: port,
              floor: floor,
              description: description,
              image: image,
            )
            .run();

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: CamerasStatus.error,
          message: failure.toString(),
        ),
      ),
      (camera) {
        final updatedCameras = [camera, ...?state.model?.cameras];
        final updatedModel =
            state.model?.copyWith(cameras: updatedCameras) ??
            CamerasByCampusModel(
              currentPage: 1,
              cameras: updatedCameras,
              nextPageUrl: null,
              perPage: 0,
              total: updatedCameras.length,
            );
        emit(state.copyWith(status: CamerasStatus.added, model: updatedModel));
      },
    );
  }

  Future<void> updateCamera(CameraModel camera) async {
    emit(state.copyWith(status: CamerasStatus.submitting));
    final result = await _repository.updateCamera(camera: camera).run();

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: CamerasStatus.error,
          message: failure.toString(),
        ),
      ),
      (updatedCamera) {
        final updatedCameras =
            state.model!.cameras.map((c) {
              return c.id == updatedCamera.id ? updatedCamera : c;
            }).toList();

        final updatedModel = state.model!.copyWith(cameras: updatedCameras);

        emit(
          state.copyWith(status: CamerasStatus.updated, model: updatedModel),
        );
      },
    );
  }

  Future<void> updateCameraImage({
    required CameraModel camera,
    required Uint8List image,
  }) async {
    emit(state.copyWith(status: CamerasStatus.submitting));
    final result =
        await _repository.updateCameraImage(camera: camera, image: image).run();

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: CamerasStatus.error,
          message: failure.toString(),
        ),
      ),
      (updatedCamera) {
        final updatedCameras =
            state.model!.cameras.map((c) {
              return c.id == updatedCamera.id ? updatedCamera : c;
            }).toList();

        final updatedModel = state.model!.copyWith(cameras: updatedCameras);

        emit(
          state.copyWith(
            status: CamerasStatus.imageUpdated,
            model: updatedModel,
          ),
        );
      },
    );
  }

  Future<void> deleteCamera(int cameraId) async {
    emit(state.copyWith(status: CamerasStatus.submitting));
    final result = await _repository.deleteCamera(id: cameraId).run();

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: CamerasStatus.error,
          message: failure.toString(),
        ),
      ),
      (success) {
        if (success) {
          final updatedCameras =
              state.model!.cameras.where((c) => c.id != cameraId).toList();
          final updatedModel = state.model!.copyWith(cameras: updatedCameras);

          emit(
            state.copyWith(status: CamerasStatus.deleted, model: updatedModel),
          );
        } else {
          emit(
            state.copyWith(
              status: CamerasStatus.error,
              message: "Failed to delete camera",
            ),
          );
        }
      },
    );
  }
}
