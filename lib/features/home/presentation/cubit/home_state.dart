part of 'home_cubit.dart';

enum HomeStatus {
  initial,
  pageChanged,
  loggingOut,
  loggedOut,
  logoutError,
  fetchingUserDetails,
  fetchedUserDetails,
  fetchingError,
}

class HomeState extends Equatable {
  final int currentPageIndex;
  final HomeStatus status;
  final UserModel? userModel;
  final String? errorMessage;

  const HomeState({
    this.currentPageIndex = 0,
    this.status = HomeStatus.initial,
    this.userModel,
    this.errorMessage,
  });

  HomeState copyWith({
    int? currentPageIndex,
    HomeStatus? status,
    UserModel? userModel,
    String? errorMessage,
  }) {
    return HomeState(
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
