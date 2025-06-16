import 'dart:math';

import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../../core/utilities/failure.dart';
import '../../../../../shared/data/models/image_model.dart';
import '../../../../../shared/data/repositories/user_repository.dart';
import '../../../../campus_areas/data/models/campus_area_model.dart';
import '../../../../campus_areas/data/repositories/campus_areas_repository.dart';
import '../../../data/enums/user_role_enum.dart';
import '../../../data/models/user_model.dart';
import '../../../data/repositories/user_details_repository.dart';

part 'user_details_state.dart';

class UserDetailsCubit extends Cubit<UserDetailsState> {
  UserDetailsCubit({required UserDetailsMode mode})
    : super(UserDetailsState(mode: mode));

  final _repository = UserDetailsRepository();
  final _campusRepository = CampusAreasRepository();
  final _userRepository = UserRepository();

  void init(
    BuildContext context, {
    required int? userId,
    bool fetchCurrentUser = false,
  }) async {
    emit(state.copyWith(status: UserDetailsStatus.loading));
    final campusResult = await _campusRepository.getCampusAreas().run();
    campusResult.fold(
      (failure) {
        final errorMessage = failure.resolve(context);
        emit(
          state.copyWith(
            status: UserDetailsStatus.errorLoading,
            errorMessage: errorMessage,
          ),
        );
      },
      (campusModel) {
        final campusAreas = campusModel.campusAreas;
        if (state.mode == UserDetailsMode.adding) {
          emit(
            state.copyWith(
              status: UserDetailsStatus.loaded,
              campusAreas: campusAreas,
            ),
          );
        } else if (userId != null) {
          _fetchUser(
            context,
            userId: userId,
            campusAreas: campusAreas,
            fetchCurrentUser: fetchCurrentUser,
          );
        } else {
          emit(
            state.copyWith(
              status: UserDetailsStatus.errorLoading,
              errorMessage: 'User ID is required for viewing or editing',
            ),
          );
        }
      },
    );
  }

  void _fetchUser(
    BuildContext context, {
    required int userId,
    required List<CampusAreaModel> campusAreas,
    bool fetchCurrentUser = false,
  }) async {
    final Either<Failure, UserModel> result;
    if (fetchCurrentUser) {
      result = await _userRepository.getCurrentUser().run();
    } else {
      result = await _repository.getUser(id: userId).run();
    }
    result.fold(
      (failure) {
        final errorMessage = failure.resolve(context);
        emit(
          state.copyWith(
            status: UserDetailsStatus.errorLoading,
            errorMessage: errorMessage,
          ),
        );
      },
      (user) => emit(
        state.copyWith(
          status: UserDetailsStatus.loaded,
          user: user,
          campusAreas: campusAreas,
        ),
      ),
    );
  }

  Future<void> addUser(
    BuildContext context, {
    required int roleId,
    required int campusAreaId,
    required String username,
    required String password,
    required String passwordConfirmation,
    required String firstName,
    required String lastName,
    required String phoneNumber,
    required String address,
    required String jobTitle,
    required Uint8List image,
  }) async {
    emit(state.copyWith(status: UserDetailsStatus.submitting));
    final result =
        await _repository
            .addUser(
              roleId: roleId,
              campusAreaId: campusAreaId,
              username: username,
              password: password,
              passwordConfirmation: passwordConfirmation,
              firstName: firstName,
              lastName: lastName,
              phoneNumber: phoneNumber,
              address: address,
              jobTitle: jobTitle,
              image: image,
            )
            .run();
    result.fold(
      (failure) {
        final errorMessage = failure.resolve(context);
        emit(
          state.copyWith(
            status: UserDetailsStatus.errorSubmitting,
            errorMessage: errorMessage,
          ),
        );
      },
      (user) =>
          emit(state.copyWith(status: UserDetailsStatus.submitted, user: user)),
    );
  }

  Future<void> updateUser(
    BuildContext context, {
    required int userId,
    required String username,
    required int campusAreaId,
    required String firstName,
    required String lastName,
    required String phoneNumber,
    required String address,
    required String jobTitle,
  }) async {
    emit(state.copyWith(status: UserDetailsStatus.submitting));
    final result =
        await _repository
            .updateUser(
              userId: userId,
              username: username,
              campusAreaId: campusAreaId,
              firstName: firstName,
              lastName: lastName,
              phoneNumber: phoneNumber,
              address: address,
              jobTitle: jobTitle,
            )
            .run();
    result.fold(
      (failure) {
        final errorMessage = failure.resolve(context);
        emit(
          state.copyWith(
            status: UserDetailsStatus.errorSubmitting,
            errorMessage: errorMessage,
          ),
        );
      },
      (updatedUser) {
        emit(
          state.copyWith(
            status: UserDetailsStatus.submitted,
            user: updatedUser,
          ),
        );
      },
    );
  }

  Future<void> updateProfileImage(
    BuildContext context, {
    required int userId,
    required Uint8List image,
  }) async {
    emit(state.copyWith(status: UserDetailsStatus.submitting));
    final result =
        await _repository
            .updateProfileImage(userId: userId, image: image)
            .run();
    result.fold(
      (failure) {
        final errorMessage = failure.resolve(context);
        emit(
          state.copyWith(
            status: UserDetailsStatus.errorSubmitting,
            errorMessage: errorMessage,
          ),
        );
      },
      (url) {
        final updatedUser = state.user!.copyWith(
          profile: state.user!.profile!.copyWith(image: ImageModel(url: url)),
        );
        emit(
          state.copyWith(
            status: UserDetailsStatus.submitted,
            user: updatedUser,
          ),
        );
      },
    );
  }

  final _rng = Random();

  String _randomLetters(int length) {
    const letters = 'abcdefghijklmnopqrstuvwxyz';
    return List.generate(
      length,
      (_) => letters[_rng.nextInt(letters.length)],
    ).join();
  }

  String _randomDigits(int length) {
    return List.generate(length, (_) => _rng.nextInt(10).toString()).join();
  }

  String generateUsername(String role) {
    return '$role.${_randomLetters(5)}${_randomDigits(2)}';
  }
}
