part of 'violations_cubit.dart';

enum CampusAreasStatus { initial, loading, loaded, error }

enum ViolationsStatus { initial, loading, loaded, loadingMore, error }

class ViolationsState extends Equatable {
  final CampusAreasStatus campusAreasStatus;
  final List<CampusAreaModel> campusAreas;
  final String? campusAreasMessage;
  final ViolationsStatus violationsStatus;
  final ViolationsModel? violationsModel;
  final String? violationsMessage;
  final String? selectedStatus;
  final ViolationTypes? selectedViolationType;
  final CampusAreaModel? selectedCampusArea;
  final TimeFilterTypes? selectedTime;
  final String searchQuery;

  const ViolationsState({
    this.campusAreasStatus = CampusAreasStatus.initial,
    this.campusAreas = const [],
    this.campusAreasMessage,
    this.violationsStatus = ViolationsStatus.initial,
    this.violationsModel,
    this.violationsMessage,
    this.selectedStatus,
    this.selectedViolationType,
    this.selectedCampusArea,
    this.selectedTime,
    this.searchQuery = '',
  });

  ViolationsState copyWith({
    CampusAreasStatus? campusAreasStatus,
    List<CampusAreaModel>? campusAreas,
    String? campusAreasMessage,
    ViolationsStatus? violationsStatus,
    ViolationsModel? violationsModel,
    String? violationsMessage,
    String? selectedStatus,
    ViolationTypes? selectedViolationType,
    CampusAreaModel? selectedCampusArea,
    TimeFilterTypes? selectedTime,
    String? searchQuery,
  }) {
    return ViolationsState(
      campusAreasStatus: campusAreasStatus ?? this.campusAreasStatus,
      campusAreas: campusAreas ?? this.campusAreas,
      campusAreasMessage: campusAreasMessage,
      violationsStatus: violationsStatus ?? this.violationsStatus,
      violationsModel: violationsModel ?? this.violationsModel,
      violationsMessage: violationsMessage,
      selectedStatus: selectedStatus ?? this.selectedStatus,
      selectedViolationType:
          selectedViolationType ?? this.selectedViolationType,
      selectedCampusArea: selectedCampusArea ?? this.selectedCampusArea,
      selectedTime: selectedTime ?? this.selectedTime,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }

  @override
  List<Object?> get props => [
    campusAreasStatus,
    campusAreas,
    campusAreasMessage,
    violationsStatus,
    violationsModel,
    violationsMessage,
    selectedStatus,
    selectedViolationType,
    selectedCampusArea,
    selectedTime,
    searchQuery,
  ];
}
