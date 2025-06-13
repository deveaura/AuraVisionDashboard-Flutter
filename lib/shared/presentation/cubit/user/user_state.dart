part of 'user_cubit.dart';

enum UserStatus {
  initial,
  loggingOut,
  loggedOut,
  logoutError,
  fetchingUserDetails,
  fetchedUserDetails,
  fetchingError,
}

class UserState extends Equatable {
  final UserStatus status;
  final UserModel? userModel;
  final String? errorMessage;

  const UserState({
    this.status = UserStatus.initial,
    this.userModel,
    this.errorMessage,
  });

  UserState copyWith({
    UserStatus? status,
    UserModel? userModel,
    String? errorMessage,
  }) {
    return UserState(
      status: status ?? this.status,
      userModel: userModel ?? this.userModel,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, userModel, errorMessage];
}
