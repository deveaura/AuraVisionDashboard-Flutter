part of 'user_details_cubit.dart';

enum UserDetailsMode { viewing, adding, editing }

enum UserDetailsStatus {
  initial,
  loading,
  loaded,
  errorLoading,
  submitting,
  submitted,
  errorSubmitting,
}

class UserDetailsState extends Equatable {
  final UserDetailsMode mode;
  final UserModel? user;
  final UserDetailsStatus status;
  final String? errorMessage;
  final List<CampusAreaModel> campusAreas;

  const UserDetailsState({
    required this.mode,
    this.user,
    this.status = UserDetailsStatus.initial,
    this.errorMessage,
    this.campusAreas = const [],
  });

  UserDetailsState copyWith({
    UserDetailsMode? mode,
    UserModel? user,
    UserDetailsStatus? status,
    String? errorMessage,
    List<CampusAreaModel>? campusAreas,
    List<UserRole>? roles,
  }) {
    return UserDetailsState(
      mode: mode ?? this.mode,
      user: user ?? this.user,
      status: status ?? this.status,
      errorMessage: errorMessage,
      campusAreas: campusAreas ?? this.campusAreas,
    );
  }

  @override
  List<Object?> get props => [mode, user, status, errorMessage, campusAreas];
}
