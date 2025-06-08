part of 'settings_cubit.dart';

enum SettingsStatus { initial, changingPassword, passwordChanged, error }

final class SettingsState extends Equatable {
  final SettingsStatus status;
  final String? errorMessage;

  const SettingsState({
    this.status = SettingsStatus.initial,
    this.errorMessage,
  });

  SettingsState copyWith({SettingsStatus? status, String? errorMessage}) {
    return SettingsState(
      status: status ?? this.status,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, errorMessage];
}
