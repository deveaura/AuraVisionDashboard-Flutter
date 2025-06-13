part of 'cameras_cubit.dart';

enum CamerasStatus {
  initial,
  loading,
  loadingMore,
  loaded,
  submitting,
  added,
  updated,
  imageUpdated,
  deleted,
  error,
}

enum CampusAreasStatus { initial, loading, loaded, error }

class CamerasState extends Equatable {
  final CamerasStatus status;
  final CamerasByCampusModel? model;
  final String? message;
  final bool isEditMode;

  final List<CampusAreaModel> campusAreas;
  final CampusAreasStatus campusAreasStatus;
  final String? campusAreasMessage;
  final CampusAreaModel? selectedCampusArea;

  final String searchQuery;
  final int? floorFilter;

  const CamerasState({
    this.status = CamerasStatus.initial,
    this.model,
    this.message,
    this.isEditMode = false,
    this.campusAreas = const [],
    this.campusAreasStatus = CampusAreasStatus.initial,
    this.campusAreasMessage,
    this.selectedCampusArea,
    this.searchQuery = '',
    this.floorFilter,
  });

  CamerasState copyWith({
    CamerasStatus? status,
    CamerasByCampusModel? model,
    String? message,
    bool? isEditMode,
    List<CampusAreaModel>? campusAreas,
    CampusAreasStatus? campusAreasStatus,
    String? campusAreasMessage,
    CampusAreaModel? selectedCampusArea,
    int? adminCampusId,
    String? searchQuery,
    int? floorFilter,
  }) {
    return CamerasState(
      status: status ?? this.status,
      model: model ?? this.model,
      message: message,
      isEditMode: isEditMode ?? this.isEditMode,
      campusAreas: campusAreas ?? this.campusAreas,
      campusAreasStatus: campusAreasStatus ?? this.campusAreasStatus,
      campusAreasMessage: campusAreasMessage,
      selectedCampusArea: selectedCampusArea ?? this.selectedCampusArea,
      searchQuery: searchQuery ?? this.searchQuery,
      floorFilter: floorFilter ?? this.floorFilter,
    );
  }

  @override
  List<Object?> get props => [
    status,
    model,
    message,
    isEditMode,
    campusAreas,
    campusAreasStatus,
    campusAreasMessage,
    selectedCampusArea,
    searchQuery,
    floorFilter,
  ];
}
