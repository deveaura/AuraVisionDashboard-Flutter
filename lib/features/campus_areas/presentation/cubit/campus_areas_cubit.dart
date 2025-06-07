import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/campus_area_model.dart';
import '../../data/repositories/campus_areas_repository.dart';

part 'campus_areas_state.dart';

class CampusAreasCubit extends Cubit<CampusAreasState> {
  CampusAreasCubit() : super(const CampusAreasState());

  final _repository = CampusAreasRepository();

  Future<void> init(BuildContext context) async {
    emit(CampusAreasState());
    await fetchCampusAreas(context);
  }

  Future<void> fetchCampusAreas(BuildContext context) async {
    emit(state.copyWith(status: CampusAreasStatus.loading));
    final result = await _repository.getCampusAreas().run();
    result.fold(
      (failure) {
        final errorMessage = failure.resolve(context);
        emit(
          state.copyWith(
            status: CampusAreasStatus.error,
            message: errorMessage,
          ),
        );
      },
      (model) => emit(
        state.copyWith(
          status: CampusAreasStatus.loaded,
          campusAreas: model.campusAreas,
        ),
      ),
    );
  }

  Future<void> addCampusArea(
    BuildContext context, {
    required String name,
    required String description,
    required String floors,
  }) async {
    emit(state.copyWith(status: CampusAreasStatus.submitting));
    final result =
        await _repository
            .addCampusArea(name: name, description: description, floors: floors)
            .run();
    result.fold(
      (failure) {
        final errorMessage = failure.resolve(context);
        emit(
          state.copyWith(
            status: CampusAreasStatus.error,
            message: errorMessage,
          ),
        );
      },
      (campusArea) => emit(
        state.copyWith(
          status: CampusAreasStatus.added,
          campusAreas: List.from(state.campusAreas)..add(campusArea),
        ),
      ),
    );
  }

  Future<void> updateCampusArea(
    BuildContext context, {
    required CampusAreaModel updatedArea,
  }) async {
    emit(state.copyWith(status: CampusAreasStatus.submitting));
    final result =
        await _repository.updateCampusArea(campusArea: updatedArea).run();
    result.fold(
      (failure) {
        final errorMessage = failure.resolve(context);
        emit(
          state.copyWith(
            status: CampusAreasStatus.error,
            message: errorMessage,
          ),
        );
      },
      (campusArea) {
        final updatedList =
            state.campusAreas.map((area) {
              return area.id == campusArea.id ? campusArea : area;
            }).toList();
        emit(
          state.copyWith(
            status: CampusAreasStatus.updated,
            campusAreas: updatedList,
          ),
        );
      },
    );
  }

  Future<void> deleteCampusArea(
    BuildContext context, {
    required int campusAreaId,
  }) async {
    emit(state.copyWith(status: CampusAreasStatus.submitting));
    final result = await _repository.deleteCampusArea(campusAreaId).run();
    result.fold(
      (failure) {
        final errorMessage = failure.resolve(context);
        emit(
          state.copyWith(
            status: CampusAreasStatus.error,
            message: errorMessage,
          ),
        );
      },
      (_) {
        final updatedList =
            state.campusAreas.where((area) => area.id != campusAreaId).toList();
        emit(
          state.copyWith(
            status: CampusAreasStatus.deleted,
            campusAreas: updatedList,
          ),
        );
      },
    );
  }

  Future<void> sendCampusBroadcast(
    BuildContext context, {
    required int campusAreaId,
    required String title,
    required String message,
  }) async {
    emit(state.copyWith(status: CampusAreasStatus.sendingBroadcast));
    final result =
        await _repository
            .sendCampusNotification(
              campusAreaId: campusAreaId,
              title: title,
              message: message,
            )
            .run();
    result.fold(
      (failure) {
        final errorMessage = failure.resolve(context);
        emit(
          state.copyWith(
            status: CampusAreasStatus.error,
            message: errorMessage,
          ),
        );
      },
      (success) {
        if (success) {
          emit(state.copyWith(status: CampusAreasStatus.broadcastSent));
        } else {
          emit(
            state.copyWith(
              status: CampusAreasStatus.error,
              message: "Failed to send broadcast to campus",
            ),
          );
        }
      },
    );
  }

  void clearMessage() {
    emit(state.copyWith(message: null));
  }
}
