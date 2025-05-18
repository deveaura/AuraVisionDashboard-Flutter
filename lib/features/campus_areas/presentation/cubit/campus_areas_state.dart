// lib/features/campus_areas/presentation/cubit/campus_areas_state.dart

part of 'campus_areas_cubit.dart';

enum CampusAreasStatus {
  initial,
  loading,
  loaded,
  submitting,
  added,
  updated,
  deleted,
  error,
}

class CampusAreasState extends Equatable {
  final CampusAreasStatus status;
  final List<CampusAreaModel> campusAreas;
  final String? message;

  const CampusAreasState({
    this.status = CampusAreasStatus.initial,
    this.campusAreas = const [],
    this.message,
  });

  CampusAreasState copyWith({
    CampusAreasStatus? status,
    List<CampusAreaModel>? campusAreas,
    String? message,
  }) {
    return CampusAreasState(
      status: status ?? this.status,
      campusAreas: campusAreas ?? this.campusAreas,
      message: message,
    );
  }

  @override
  List<Object?> get props => [status, campusAreas, message];
}
