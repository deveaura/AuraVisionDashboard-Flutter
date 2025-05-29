import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/campus_area_model.dart';
import '../../data/repositories/campus_areas_repository.dart';

part 'campus_areas_state.dart';

class CampusAreasCubit extends Cubit<CampusAreasState> {
  CampusAreasCubit() : super(const CampusAreasState());

  final _repository = CampusAreasRepository();

  Future<void> fetchCampusAreas() async {
    emit(state.copyWith(status: CampusAreasStatus.loading));
    final result = await _repository.getCampusAreas().run();
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: CampusAreasStatus.error,
          message: failure.toString(),
        ),
      ),
      (model) => emit(
        state.copyWith(
          status: CampusAreasStatus.loaded,
          campusAreas: model.campusAreas,
        ),
      ),
    );
  }

  Future<void> addCampusArea({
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
      (failure) => emit(
        state.copyWith(
          status: CampusAreasStatus.error,
          message: failure.toString(),
        ),
      ),
      (campusArea) => emit(
        state.copyWith(
          status: CampusAreasStatus.added,
          campusAreas: List.from(state.campusAreas)..add(campusArea),
        ),
      ),
    );
  }

  Future<void> updateCampusArea(CampusAreaModel updatedArea) async {
    emit(state.copyWith(status: CampusAreasStatus.submitting));
    final result =
        await _repository.updateCampusArea(campusArea: updatedArea).run();
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: CampusAreasStatus.error,
          message: failure.toString(),
        ),
      ),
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

  Future<void> deleteCampusArea(int id) async {
    emit(state.copyWith(status: CampusAreasStatus.submitting));
    final result = await _repository.deleteCampusArea(id).run();
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: CampusAreasStatus.error,
          message: failure.toString(),
        ),
      ),
      (_) {
        final updatedList =
            state.campusAreas.where((area) => area.id != id).toList();
        emit(
          state.copyWith(
            status: CampusAreasStatus.deleted,
            campusAreas: updatedList,
          ),
        );
      },
    );
  }

  Future<void> sendCampusBroadcast({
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
      (failure) => emit(
        state.copyWith(
          status: CampusAreasStatus.error,
          message: failure.toString(),
        ),
      ),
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
