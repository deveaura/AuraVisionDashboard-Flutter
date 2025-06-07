import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../campus_areas/data/models/campus_area_model.dart';
import '../../../../campus_areas/data/repositories/campus_areas_repository.dart';
import '../../../data/enums/user_role_enum.dart';
import '../../../data/models/user_model.dart';
import '../../../data/models/users_model.dart';
import '../../../data/repositories/users_repository.dart';

part 'users_state.dart';

class UsersCubit extends Cubit<UsersState> {
  UsersCubit() : super(const UsersState());

  final _repository = UsersRepository();
  final _campusRepository = CampusAreasRepository();

  Future<void> init(BuildContext context) async {
    emit(UsersState());
    await loadCampusAreas(context);
  }

  Future<void> loadCampusAreas(BuildContext context) async {
    emit(state.copyWith(campusAreasStatus: CampusAreasStatus.loading));
    final result = await _campusRepository.getCampusAreas().run();
    result.fold(
      (failure) {
        final errorMessage = failure.resolve(context);
        emit(
          state.copyWith(
            campusAreasStatus: CampusAreasStatus.error,
            campusAreasMessage: errorMessage,
          ),
        );
      },
      (model) {
        emit(
          state.copyWith(
            campusAreasStatus: CampusAreasStatus.loaded,
            campusAreas: model.campusAreas,
          ),
        );
        fetchInitialUsers(context, campusArea: null, role: null);
      },
    );
  }

  Future<void> fetchInitialUsers(
    BuildContext context, {
    required CampusAreaModel? campusArea,
    required UserRole? role,
    String? search,
  }) async {
    emit(
      UsersState(
        status: UsersStatus.loading,
        selectedCampusArea: campusArea,
        selectedRole: role,
        searchQuery: search ?? state.searchQuery,
        usersModel: null,
        message: null,
        campusAreas: state.campusAreas,
        campusAreasStatus: state.campusAreasStatus,
        campusAreasMessage: state.campusAreasMessage,
      ),
    );

    final result =
        await _repository
            .getUsers(
              campusAreaId: state.selectedCampusArea?.id,
              role: state.selectedRole,
              search: state.searchQuery.isEmpty ? null : state.searchQuery,
            )
            .run();

    result.fold(
      (failure) {
        final errorMessage = failure.resolve(context);
        emit(
          state.copyWith(
            status: UsersStatus.error,
            message: errorMessage,
            usersModel: null,
          ),
        );
      },
      (model) => emit(
        state.copyWith(
          status: UsersStatus.loaded,
          usersModel: model,
          message: null,
        ),
      ),
    );
  }

  Future<void> fetchNextPage(BuildContext context) async {
    if (state.status == UsersStatus.loadingMore) return;
    if (state.usersModel?.nextPageUrl == null) return;

    emit(state.copyWith(status: UsersStatus.loadingMore));

    final result =
        await _repository
            .getUsers(
              nextUrl: state.usersModel!.nextPageUrl,
              campusAreaId: state.selectedCampusArea?.id,
              role: state.selectedRole,
              search: state.searchQuery.isEmpty ? null : state.searchQuery,
            )
            .run();

    result.fold(
      (failure) {
        final errorMessage = failure.resolve(context);
        emit(state.copyWith(status: UsersStatus.error, message: errorMessage));
      },
      (nextModel) {
        final updatedUsers = List<UserModel>.from(state.usersModel!.userModels)
          ..addAll(nextModel.userModels);
        final updatedModel = nextModel.copyWith(userModels: updatedUsers);
        emit(
          state.copyWith(
            status: UsersStatus.loaded,
            usersModel: updatedModel,
            message: null,
          ),
        );
      },
    );
  }

  void changeSelectedCampusArea(
    BuildContext context, {
    required CampusAreaModel? campusArea,
  }) {
    fetchInitialUsers(
      context,
      campusArea: campusArea,
      role: state.selectedRole,
    );
  }

  void changeSelectedRole(BuildContext context, {required UserRole? role}) {
    fetchInitialUsers(
      context,
      role: role,
      campusArea: state.selectedCampusArea,
    );
  }

  void updateSearchQuery(BuildContext context, {required String query}) {
    fetchInitialUsers(
      context,
      search: query,
      campusArea: state.selectedCampusArea,
      role: state.selectedRole,
    );
  }

  Future<void> resetUserPassword(
    BuildContext context, {
    required int userId,
    required String password,
    required String passwordConfirmation,
  }) async {
    emit(state.copyWith(status: UsersStatus.changingPassword));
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
        emit(state.copyWith(status: UsersStatus.error, message: errorMessage));
      },
      (success) {
        if (success) {
          emit(state.copyWith(status: UsersStatus.passwordChanged));
        } else {
          emit(
            state.copyWith(
              status: UsersStatus.error,
              message: "Failed to reset password",
            ),
          );
        }
      },
    );
  }

  Future<void> updateUserStatus(
    BuildContext context, {
    required int userId,
    required bool isActive,
  }) async {
    emit(state.copyWith(status: UsersStatus.changingStatus));
    final result =
        await _repository
            .updateUserStatus(userId: userId, isActive: isActive)
            .run();
    result.fold(
      (failure) {
        final errorMessage = failure.resolve(context);
        emit(state.copyWith(status: UsersStatus.error, message: errorMessage));
      },
      (success) {
        if (success) {
          final updatedUser = state.usersModel!.userModels
              .firstWhere((u) => u.id == userId)
              .copyWith(status: isActive);

          final index = state.usersModel!.userModels.indexWhere(
            (u) => u.id == userId,
          );

          final updatedUsers = state.usersModel!.copyWith();
          updatedUsers.userModels[index] = updatedUser;

          emit(
            state.copyWith(
              status: UsersStatus.statusChanged,
              usersModel: updatedUsers,
            ),
          );
        } else {
          emit(
            state.copyWith(
              status: UsersStatus.error,
              message: "Failed to update user status",
            ),
          );
        }
      },
    );
  }

  Future<void> sendUserNotification(
    BuildContext context, {
    required int userId,
    required String title,
    required String message,
  }) async {
    emit(state.copyWith(status: UsersStatus.sendingNotification));
    final result =
        await _repository
            .sendPersonalNotification(
              userId: userId,
              title: title,
              message: message,
            )
            .run();
    result.fold(
      (failure) {
        final errorMessage = failure.resolve(context);
        emit(state.copyWith(status: UsersStatus.error, message: errorMessage));
      },
      (success) {
        if (success) {
          emit(state.copyWith(status: UsersStatus.notificationSent));
        } else {
          emit(
            state.copyWith(
              status: UsersStatus.error,
              message: "Failed to send notification to user",
            ),
          );
        }
      },
    );
  }

  void applyUserAddition(UserModel newUser) {
    final updatedUserModels = state.usersModel!.userModels;
    updatedUserModels.insert(0, newUser);
    final updatedModel = state.usersModel!.copyWith(
      userModels: updatedUserModels,
    );
    emit(state.copyWith(usersModel: updatedModel));
  }

  void applyUserUpdate(UserModel updatedUser) {
    final updatedUserModels = state.usersModel!.userModels;
    final index = updatedUserModels.indexWhere((u) => u.id == updatedUser.id);
    updatedUserModels[index] = updatedUser;
    final updatedModel = state.usersModel!.copyWith(
      userModels: updatedUserModels,
    );
    emit(state.copyWith(usersModel: updatedModel));
  }
}
