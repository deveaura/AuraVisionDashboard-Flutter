import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../../../core/utilities/globals.dart';
import '../../../../features/users/data/models/user_model.dart';
import '../../../data/repositories/user_repository.dart';

part 'user_state.dart';

class UserCubit extends Cubit<UserState> {
  UserCubit() : super(const UserState());

  final _repository = UserRepository();
  final _storage = getIt.get<FlutterSecureStorage>();

  Future<void> init(BuildContext context) async {
    await _getCurrentUser(context);
  }

  Future<void> _getCurrentUser(BuildContext context) async {
    emit(state.copyWith(status: UserStatus.fetchingUserDetails));
    final result = await _repository.getCurrentUser().run();
    result.fold(
      (failure) {
        final errorMessage = failure.resolve(context);
        emit(
          state.copyWith(
            status: UserStatus.logoutError,
            errorMessage: errorMessage,
          ),
        );
      },
      (model) {
        emit(
          state.copyWith(
            status: UserStatus.fetchedUserDetails,
            userModel: model,
          ),
        );
      },
    );
  }

  Future<void> logout() async {
    emit(state.copyWith(status: UserStatus.loggingOut));
    final result = await _repository.logout().run();
    result.fold(
      (failure) {
        emit(state.copyWith(status: UserStatus.logoutError));
      },
      (_) async {
        await _storage.deleteAll();
        emit(state.copyWith(status: UserStatus.loggedOut));
      },
    );
  }
}
