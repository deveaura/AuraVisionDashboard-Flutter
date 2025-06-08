import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/repositories/settings_repository.dart';

part 'settings_state.dart';

class SettingsCubit extends Cubit<SettingsState> {
  SettingsCubit() : super(SettingsState());

  final _repository = SettingsRepository();

  Future<void> resetUserPassword(
    BuildContext context, {
    required int userId,
    required String password,
    required String passwordConfirmation,
  }) async {
    emit(state.copyWith(status: SettingsStatus.changingPassword));
    final result =
        await _repository
            .resetUserPassword(
              userId: userId,
              password: password,
              passwordConfirmation: passwordConfirmation,
            )
            .run();
    result.fold(
      (failure) {
        final errorMessage = failure.resolve(context);
        emit(
          state.copyWith(
            status: SettingsStatus.error,
            errorMessage: errorMessage,
          ),
        );
      },
      (success) {
        if (success) {
          emit(state.copyWith(status: SettingsStatus.passwordChanged));
        } else {
          emit(
            state.copyWith(
              status: SettingsStatus.error,
              errorMessage: "Failed to reset password",
            ),
          );
        }
      },
    );
  }
}
