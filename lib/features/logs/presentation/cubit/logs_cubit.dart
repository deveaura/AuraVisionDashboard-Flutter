import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/models/log_model.dart';
import '../../data/models/logs_model.dart';
import '../../data/repositories/logs_repository.dart';

part 'logs_state.dart';

class LogsCubit extends Cubit<LogsState> {
  final LogsRepository _repository;

  LogsCubit({LogsRepository? repository})
    : _repository = repository ?? LogsRepository(),
      super(const LogsState());

  Future<void> init(BuildContext context) async {
    await fetchInitialLogs(context, time: null);
  }

  Future<void> fetchInitialLogs(
    BuildContext context, {
    required String? time,
    String? searchUser,
    String? searchEvent,
  }) async {
    emit(
      LogsState(
        status: LogsStatus.loading,
        logsModel: null,
        message: null,
        selectedTime: time,
        searchUser: searchUser ?? state.searchUser,
        searchEvent: searchEvent ?? state.searchEvent,
      ),
    );

    final result =
        await _repository
            .getLogs(
              nextUrl: null,
              search: state.searchUser.isNotEmpty ? state.searchUser : null,
              event: state.searchEvent.isNotEmpty ? state.searchEvent : null,
              time: state.selectedTime,
            )
            .run();

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: LogsStatus.error,
          message: failure.resolve(context),
        ),
      ),
      (model) =>
          emit(state.copyWith(status: LogsStatus.loaded, logsModel: model)),
    );
  }

  Future<void> fetchNextPage(BuildContext context) async {
    if (state.status == LogsStatus.loadingMore) return;
    if (state.logsModel?.nextPageUrl == null) return;

    emit(state.copyWith(status: LogsStatus.loadingMore));

    final result =
        await _repository
            .getLogs(
              nextUrl: state.logsModel!.nextPageUrl,
              search: state.searchUser,
              event: state.searchEvent,
              time: state.selectedTime,
            )
            .run();

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: LogsStatus.error,
          message: failure.resolve(context),
        ),
      ),
      (nextModel) {
        final updatedLogs = List<LogModel>.from(state.logsModel!.logModels)
          ..addAll(nextModel.logModels);
        final updatedModel = state.logsModel!.copyWith(
          logModels: updatedLogs,
          currentPage: nextModel.currentPage,
          nextPageUrl: nextModel.nextPageUrl,
          perPage: nextModel.perPage,
        );
        emit(
          state.copyWith(
            status: LogsStatus.loaded,
            logsModel: updatedModel,
            message: null,
          ),
        );
      },
    );
  }

  void changeSelectedTime(BuildContext context, String? time) {
    fetchInitialLogs(context, time: time);
  }

  void changeSearchEvent(BuildContext context, String? event) {
    fetchInitialLogs(context, searchEvent: event, time: state.selectedTime);
  }

  void updateSearchUser(BuildContext context, String username) {
    fetchInitialLogs(context, searchUser: username, time: state.selectedTime);
  }

  void clearMessage() {
    emit(state.copyWith(message: null));
  }
}
