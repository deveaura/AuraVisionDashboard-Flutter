part of 'home_cubit.dart';

enum HomeStatus { initial, pageChanged }

class HomeState extends Equatable {
  final int currentPageIndex;
  final HomeStatus status;

  const HomeState({
    this.currentPageIndex = 0,
    this.status = HomeStatus.initial,
  });

  HomeState copyWith({int? currentPageIndex, HomeStatus? status}) {
    return HomeState(
      currentPageIndex: currentPageIndex ?? this.currentPageIndex,
      status: status ?? this.status,
    );
  }

  @override
  List<Object?> get props => [currentPageIndex, status];
}
