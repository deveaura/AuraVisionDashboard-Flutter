import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../../../core/utilities/globals.dart';
import '../../../users/data/models/user_model.dart';
import '../../data/repositories/home_repository.dart';

part 'home_state.dart';

class HomeCubit extends Cubit<HomeState> {
  HomeCubit() : super(const HomeState());

  final _repository = HomeRepository();
  final _storage = getIt.get<FlutterSecureStorage>();

  Future<void> init(BuildContext context) async {
    await _getCurrentUser(context);
  }

  void changePage(int pageIndex) {
    emit(state.copyWith(currentPageIndex: pageIndex));
  }

  Future<void> _getCurrentUser(BuildContext context) async {
    emit(state.copyWith(status: HomeStatus.fetchingUserDetails));
    final result = await _repository.getCurrentUser().run();
    result.fold(
      (failure) {
        final errorMessage = failure.resolve(context);
        emit(
          state.copyWith(
            status: HomeStatus.logoutError,
            errorMessage: errorMessage,
          ),
        );
      },
      (model) {
        emit(
          state.copyWith(
            status: HomeStatus.fetchedUserDetails,
            userModel: model,
          ),
        );
      },
    );
  }

  Future<void> logout() async {
    emit(state.copyWith(status: HomeStatus.loggingOut));
    final result = await _repository.logout().run();
    result.fold(
      (failure) {
        emit(state.copyWith(status: HomeStatus.logoutError));
      },
      (_) async {
        await _storage.deleteAll();
        emit(state.copyWith(status: HomeStatus.loggedOut));
      },
    );
  }
}
