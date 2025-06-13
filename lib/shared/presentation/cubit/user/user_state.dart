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
  final int currentPageIndex;
  final UserStatus status;
  final UserModel? userModel;
  final String? errorMessage;

  const UserState({
    this.currentPageIndex = 0,
    this.status = UserStatus.initial,
    this.userModel,
    this.errorMessage,
  });

  UserState copyWith({
    int? currentPageIndex,
    UserStatus? status,
    UserModel? userModel,
    String? errorMessage,
  }) {
    return UserState(
      currentPageIndex: currentPageIndex ?? this.currentPageIndex,
      status: status ?? this.status,
      userModel: userModel ?? this.userModel,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    currentPageIndex,
    status,
    userModel,
    errorMessage,
  ];
}
