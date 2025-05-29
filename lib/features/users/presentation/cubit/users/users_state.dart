part of 'users_cubit.dart';

enum UsersStatus {
  initial,
  loading,
  loadingMore,
  loaded,
  changingPassword,
  passwordChanged,
  changingStatus,
  statusChanged,
  sendingNotification,
  notificationSent,
  error,
}

enum CampusAreasStatus { initial, loading, loaded, error }

class UsersState extends Equatable {
  final UsersStatus status;
  final UsersModel? usersModel;
  final String? message;
  final List<CampusAreaModel> campusAreas;
  final CampusAreasStatus campusAreasStatus;
  final String? campusAreasMessage;
  final CampusAreaModel? selectedCampusArea;
  final UserRole? selectedRole;
  final String searchQuery;

  const UsersState({
    this.status = UsersStatus.initial,
    this.usersModel,
    this.message,
    this.campusAreas = const [],
    this.campusAreasStatus = CampusAreasStatus.initial,
    this.campusAreasMessage,
    this.selectedCampusArea,
    this.selectedRole,
    this.searchQuery = '',
  });

  UsersState copyWith({
    UsersStatus? status,
    UsersModel? usersModel,
    String? message,
    List<CampusAreaModel>? campusAreas,
    CampusAreasStatus? campusAreasStatus,
    String? campusAreasMessage,
    CampusAreaModel? selectedCampusArea,
    UserRole? selectedRole,
    String? searchQuery,
  }) {
    return UsersState(
      status: status ?? this.status,
      usersModel: usersModel ?? this.usersModel,
      message: message,
      campusAreas: campusAreas ?? this.campusAreas,
      campusAreasStatus: campusAreasStatus ?? this.campusAreasStatus,
      campusAreasMessage: campusAreasMessage,
      selectedCampusArea: selectedCampusArea ?? this.selectedCampusArea,
      selectedRole: selectedRole ?? this.selectedRole,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }

  @override
  List<Object?> get props => [
    status,
    usersModel,
    message,
    campusAreas,
    campusAreasStatus,
    campusAreasMessage,
    selectedCampusArea,
    selectedRole,
    searchQuery,
  ];
}
