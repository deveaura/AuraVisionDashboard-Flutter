import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../campus_areas/data/models/campus_area_model.dart';
import '../../../campus_areas/data/repositories/campus_areas_repository.dart';
import '../../data/models/camera_model.dart';
import '../../data/models/cameras_by_campus_model.dart';
import '../../data/repositories/cameras_repositories.dart';

part 'cameras_state.dart';

class CamerasCubit extends Cubit<CamerasState> {
  CamerasCubit() : super(const CamerasState());

  final _repository = CamerasRepository();
  final _campusRepository = CampusAreasRepository();

  Future<void> init(BuildContext context, {int? adminCampusAreaId}) async {
    emit(CamerasState());
    if (adminCampusAreaId == null) {
      await loadCampusAreas(context);
    } else {
      fetchInitialCameras(context, campusAreaId: adminCampusAreaId);
    }
  }

  Future<void> loadCampusAreas(BuildContext context) async {
    emit(state.copyWith(campusAreasStatus: CampusAreasStatus.loading));
    final result = await _campusRepository.getCampusAreas().run();
    result.fold(
      (failure) {
        final errorMessage = failure.resolve(context);
        emit(
          state.copyWith(
            campusAreasStatus: CampusAreasStatus.error,
            campusAreasMessage: errorMessage,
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
          fetchInitialCameras(context, campusAreaId: firstCampus.id);
        }
      },
    );
  }

  Future<void> fetchInitialCameras(
    BuildContext context, {
    required int campusAreaId,
    String? search,
    int? floor,
  }) async {
    final campusArea =
        (state.campusAreas.isEmpty)
            ? CampusAreaModel.withIdOnly(campusAreaId)
            : state.campusAreas.firstWhere((e) => e.id == campusAreaId);

    emit(
      state.copyWith(
        status: CamerasStatus.loading,
        selectedCampusArea: campusArea,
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
      (failure) {
        final errorMessage = failure.resolve(context);
        emit(
          state.copyWith(
            status: CamerasStatus.error,
            message: errorMessage,
            model: null,
          ),
        );
      },
      (model) => emit(
        state.copyWith(
          status: CamerasStatus.loaded,
          model: model,
          message: null,
        ),
      ),
    );
  }

  Future<void> fetchNextPage(BuildContext context) async {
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
      (failure) {
        final errorMessage = failure.resolve(context);
        emit(
          state.copyWith(status: CamerasStatus.error, message: errorMessage),
        );
      },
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

  void changeSelectedCampusArea(
    BuildContext context, {
    required CampusAreaModel campusArea,
  }) {
    fetchInitialCameras(context, campusAreaId: campusArea.id);
  }

  void toggleEditMode() {
    emit(
      state.copyWith(
        status: CamerasStatus.initial,
        isEditMode: !state.isEditMode,
      ),
    );
  }

  Future<void> addCamera(
    BuildContext context, {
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
      (failure) {
        final errorMessage = failure.resolve(context);
        emit(
          state.copyWith(status: CamerasStatus.error, message: errorMessage),
        );
      },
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

  Future<void> updateCamera(
    BuildContext context, {
    required CameraModel camera,
  }) async {
    emit(state.copyWith(status: CamerasStatus.submitting));
    final result = await _repository.updateCamera(camera: camera).run();

    result.fold(
      (failure) {
        final errorMessage = failure.resolve(context);
        emit(
          state.copyWith(status: CamerasStatus.error, message: errorMessage),
        );
      },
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

  Future<void> updateCameraImage(
    BuildContext context, {
    required CameraModel camera,
    required Uint8List image,
  }) async {
    emit(state.copyWith(status: CamerasStatus.submitting));
    final result =
        await _repository.updateCameraImage(camera: camera, image: image).run();

    result.fold(
      (failure) {
        final errorMessage = failure.resolve(context);
        emit(
          state.copyWith(status: CamerasStatus.error, message: errorMessage),
        );
      },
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

  Future<void> deleteCamera(
    BuildContext context, {
    required int cameraId,
  }) async {
    emit(state.copyWith(status: CamerasStatus.submitting));
    final result = await _repository.deleteCamera(id: cameraId).run();

    result.fold(
      (failure) {
        final errorMessage = failure.resolve(context);
        emit(
          state.copyWith(status: CamerasStatus.error, message: errorMessage),
        );
      },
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
