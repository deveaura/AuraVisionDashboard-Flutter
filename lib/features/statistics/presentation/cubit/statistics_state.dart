part of 'statistics_cubit.dart';

enum StatisticsStatus { initial, loading, loaded, error }

class StatisticsState extends Equatable {
  final StatisticsStatus status;
  final StatisticsModel? statistics;
  final String? errorMessage;

  const StatisticsState({
    this.status = StatisticsStatus.initial,
    this.statistics,
    this.errorMessage,
  });

  StatisticsState copyWith({
    StatisticsStatus? status,
    StatisticsModel? statistics,
    String? errorMessage,
  }) {
    return StatisticsState(
      status: status ?? this.status,
      statistics: statistics ?? this.statistics,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, statistics, errorMessage];
}
