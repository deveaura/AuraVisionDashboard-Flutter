import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../../../../core/constants/app_preferences.dart';
import '../../../../../core/utilities/globals.dart';
import '../../../../../shared/data/models/tokens_model.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../data/repositories/security_questions_repository.dart';

part 'splash_state.dart';

class SplashCubit extends Cubit<SplashState> {
  SplashCubit() : super(SplashInitial());

  final _repository = AuthRepository();
  final _securityRepository = SecurityQuestionsRepository();
  final _storage = getIt.get<FlutterSecureStorage>();

  /// Start calling the first method required for setting up the app
  void initialize() => checkServerConnection();

  Future<void> checkServerConnection() async {
    // Check if device can connect with the backend server
    final result = await _repository.serverUp().run();

    result.fold(
      (failure) {
        emit(NoServerConnection());
      },
      (model) {
        emit(ServerConnected(timestamp: model.data.timestamp));
      },
    );
  }

  Future<void> checkAuthorizationStatus({
    required DateTime serverTimestamp,
  }) async {
    // Check if UserModel and TokensModel are saved
    final isTokensDataSaved = await _storage.containsKey(
      key: EncryptedPreferences.tokens,
    );
    final isPusherDataSaved = await _storage.containsKey(
      key: EncryptedPreferences.pusher,
    );
    if (!isTokensDataSaved || !isPusherDataSaved) {
      emit(LoginRequired());
      return;
    }

    final tokensModel = await getAuthTokens();

    // Check if access token didn't expire
    final isAccessExpired = _checkIsAccessTokenExpired(
      tokensModel,
      serverTimestamp,
    );

    if (!isAccessExpired) {
      await _storage.write(
        key: EncryptedPreferences.tokens,
        value: tokensModel.toJson(),
      );
      emit(AuthorizationGranted());
      return;
    }

    // Check if refresh token didn't expire
    final isRefreshExpired = _checkIsRefreshTokenExpired(
      tokensModel,
      serverTimestamp,
    );

    if (isRefreshExpired) {
      emit(LoginRequired());
    } else {
      emit(TokenRefreshRequired(currentRefreshToken: tokensModel.refreshToken));
    }
  }

  bool _checkIsAccessTokenExpired(
    TokensModel tokensModel,
    DateTime serverTimestamp,
  ) {
    bool isExpired = true;
    try {
      isExpired = tokensModel.accessTokenExpiresAt.isBefore(serverTimestamp);
    } on FormatException catch (e) {
      debugPrint('checkAuthorizationStatus: $e');
      emit(FormatError(e.toString()));
    }
    return isExpired;
  }

  bool _checkIsRefreshTokenExpired(
    TokensModel tokensModel,
    DateTime serverTimestamp,
  ) {
    bool isExpired = true;
    try {
      isExpired = tokensModel.refreshTokenExpiresAt.isBefore(serverTimestamp);
    } on FormatException catch (e) {
      debugPrint('checkAuthorizationStatus: $e');
      emit(FormatError(e.toString()));
    }
    return isExpired;
  }

  Future<void> refreshTokensApi({required String currentRefreshToken}) async {
    final result =
        await _repository
            .refreshTokens(currentRefreshToken: currentRefreshToken)
            .run();
    result.fold(
      (failure) async {
        await _storage.deleteAll();
        emit(TokenRefreshFailed(failure.toString()));
      },
      (model) async {
        await _storage.write(
          key: EncryptedPreferences.tokens,
          value: model.data.toJson(),
        );
        emit(AuthorizationGranted());
      },
    );
  }

  Future<void> checkSecurityQuestionsApi() async {
    final result = await _securityRepository.checkSecurityQuestions().run();
    result.fold(
      (failure) {
        emit(SecurityQuestionsSetupRequired());
      },
      (_) {
        emit(CheckedSecurityQuestions());
      },
    );
  }
}
