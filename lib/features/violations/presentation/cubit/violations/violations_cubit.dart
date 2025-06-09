import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../campus_areas/data/models/campus_area_model.dart';
import '../../../../campus_areas/data/repositories/campus_areas_repository.dart';
import '../../../data/enums/time_filter_types_enum.dart';
import '../../../data/enums/violation_types_enum.dart';
import '../../../data/models/violation_model.dart';
import '../../../data/models/violations_model.dart';
import '../../../data/repositories/violations_repository.dart';

part 'violations_state.dart';

class ViolationsCubit extends Cubit<ViolationsState> {
  ViolationsCubit() : super(const ViolationsState());

  final _repository = ViolationsRepository();
  final _campusRepository = CampusAreasRepository();

  Future<void> init(BuildContext context) async {
    emit(const ViolationsState());
    await loadCampusAreas(context);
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
        emit(
          state.copyWith(
            campusAreasStatus: CampusAreasStatus.loaded,
            campusAreas: model.campusAreas,
          ),
        );
        fetchInitialViolations(
          context,
          campusArea: null,
          violationStatus: null,
          violationType: null,
          time: null,
        );
      },
    );
  }

  Future<void> fetchInitialViolations(
    BuildContext context, {
    required CampusAreaModel? campusArea,
    required String? violationStatus,
    required ViolationTypes? violationType,
    required TimeFilterTypes? time,
    String? searchQuery,
  }) async {
    emit(
      ViolationsState(
        violationsStatus: ViolationsStatus.loading,
        campusAreas: state.campusAreas,
        campusAreasStatus: state.campusAreasStatus,
        campusAreasMessage: state.campusAreasMessage,
        violationsModel: null,
        violationsMessage: null,
        selectedCampusArea: campusArea,
        selectedStatus: violationStatus,
        selectedViolationType: violationType,
        selectedTime: time,
        searchQuery: searchQuery ?? state.searchQuery,
      ),
    );

    final result =
        await _repository
            .getViolations(
              nextUrl: null,
              search: state.searchQuery.isEmpty ? null : state.searchQuery,
              status: state.selectedStatus,
              violationTypeId: state.selectedViolationType?.id,
              campusAreaId: state.selectedCampusArea?.id,
              time: state.selectedTime?.value,
            )
            .run();

    result.fold(
      (failure) {
        final errorMessage = failure.resolve(context);
        emit(
          state.copyWith(
            violationsStatus: ViolationsStatus.error,
            violationsMessage: errorMessage,
            violationsModel: null,
          ),
        );
      },
      (model) => emit(
        state.copyWith(
          violationsStatus: ViolationsStatus.loaded,
          violationsModel: model,
          violationsMessage: null,
        ),
      ),
    );
  }

  Future<void> fetchNextPage(BuildContext context) async {
    if (state.violationsStatus == ViolationsStatus.loadingMore) return;
    if (state.violationsModel?.nextPageUrl == null) return;

    emit(state.copyWith(violationsStatus: ViolationsStatus.loadingMore));

    final result =
        await _repository
            .getViolations(
              nextUrl: state.violationsModel!.nextPageUrl,
              search: state.searchQuery,
              status: state.selectedStatus,
              violationTypeId: state.selectedViolationType?.id,
              campusAreaId: state.selectedCampusArea?.id,
              time: state.selectedTime?.value,
            )
            .run();

    result.fold(
      (failure) {
        final errorMessage = failure.resolve(context);
        emit(
          state.copyWith(
            violationsStatus: ViolationsStatus.error,
            violationsMessage: errorMessage,
          ),
        );
      },
      (nextModel) {
        final updatedViolations = List<ViolationModel>.from(
          state.violationsModel!.violationModels,
        )..addAll(nextModel.violationModels);
        final updatedModel = state.violationsModel!.copyWith(
          violationModels: updatedViolations,
          currentPage: nextModel.currentPage,
          nextPageUrl: nextModel.nextPageUrl,
          perPage: nextModel.perPage,
          total: nextModel.total,
        );
        emit(
          state.copyWith(
            violationsStatus: ViolationsStatus.loaded,
            violationsModel: updatedModel,
            violationsMessage: null,
          ),
        );
      },
    );
  }

  void changeSelectedStatus(BuildContext context, {required String? status}) {
    fetchInitialViolations(
      context,
      violationStatus: status,
      campusArea: state.selectedCampusArea,
      violationType: state.selectedViolationType,
      time: state.selectedTime,
    );
  }

  void changeSelectedViolationType(
    BuildContext context, {
    required ViolationTypes? type,
  }) {
    fetchInitialViolations(
      context,
      violationType: type,
      campusArea: state.selectedCampusArea,
      violationStatus: state.selectedStatus,
      time: state.selectedTime,
    );
  }

  void changeSelectedCampusArea(
    BuildContext context, {
    required CampusAreaModel? campusArea,
  }) {
    fetchInitialViolations(
      context,
      campusArea: campusArea,
      violationStatus: state.selectedStatus,
      violationType: state.selectedViolationType,
      time: state.selectedTime,
    );
  }

  void changeSelectedTime(
    BuildContext context, {
    required TimeFilterTypes? time,
  }) {
    fetchInitialViolations(
      context,
      time: time,
      campusArea: state.selectedCampusArea,
      violationStatus: state.selectedStatus,
      violationType: state.selectedViolationType,
    );
  }

  void updateSearchQuery(BuildContext context, {required String query}) {
    fetchInitialViolations(
      context,
      searchQuery: query,
      campusArea: state.selectedCampusArea,
      violationStatus: state.selectedStatus,
      violationType: state.selectedViolationType,
      time: state.selectedTime,
    );
  }

  void clearMessage() {
    emit(state.copyWith(violationsMessage: null));
  }
}
