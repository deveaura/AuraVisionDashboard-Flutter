import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/models/statistics_model.dart';
import '../../data/repositories/statistics_repository.dart';

part 'statistics_state.dart';

class StatisticsCubit extends Cubit<StatisticsState> {
  StatisticsCubit() : super(const StatisticsState());

  final _repository = StatisticsRepository();

  Future<void> init(BuildContext context) async {
    emit(StatisticsState());
    await fetchStatistics(context);
  }

  Future<void> fetchStatistics(BuildContext context) async {
    emit(state.copyWith(status: StatisticsStatus.loading));

    final result = await _repository.getStatistics().run();

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: StatisticsStatus.error,
          errorMessage: failure.resolve(context),
        ),
      ),
      (statistics) => emit(
        state.copyWith(status: StatisticsStatus.loaded, statistics: statistics),
      ),
    );
  }
}
