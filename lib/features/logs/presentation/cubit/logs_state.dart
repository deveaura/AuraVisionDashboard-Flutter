part of 'logs_cubit.dart';

enum LogsStatus { initial, loading, loaded, loadingMore, error }

class LogsState extends Equatable {
  final LogsStatus status;
  final LogsModel? logsModel;
  final String? message;
  final String? selectedTime;
  final String searchUser;
  final String searchEvent;

  const LogsState({
    this.status = LogsStatus.initial,
    this.logsModel,
    this.message,
    this.selectedTime,
    this.searchUser = '',
    this.searchEvent = '',
  });

  LogsState copyWith({
    LogsStatus? status,
    LogsModel? logsModel,
    String? message,
    String? selectedTime,
    String? searchUser,
    String? searchEvent,
  }) {
    return LogsState(
      status: status ?? this.status,
      logsModel: logsModel ?? this.logsModel,
      message: message ?? this.message,
      selectedTime: selectedTime ?? this.selectedTime,
      searchUser: searchUser ?? this.searchUser,
      searchEvent: searchEvent ?? this.searchEvent,
    );
  }

  @override
  List<Object?> get props => [
    status,
    logsModel,
    message,
    selectedTime,
    searchUser,
    searchEvent,
  ];
}
