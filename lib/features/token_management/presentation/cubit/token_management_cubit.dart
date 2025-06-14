import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../../../core/constants/app_preferences.dart';
import '../../../../core/utilities/failure.dart';
import '../../../../core/utilities/globals.dart';
import '../../../../shared/data/models/user_credentials_model.dart';
import '../../../../shared/data/models/tokens_model.dart';
import '../../data/repositories/token_management_repository.dart';

part 'token_management_state.dart';

class TokenManagementCubit extends Cubit<TokenManagementState> {
  TokenManagementCubit() : super(InitialState());

  final _repository = TokenManagementRepository();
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
      key: EncryptedPreferences.userCredentials,
    );
    if (!isTokensDataSaved || !isPusherDataSaved) {
      await _resolveUnauthorized();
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
      emit(Authenticated(tokensModel));
      return;
    }

    // Check if refresh token didn't expire
    final isRefreshExpired = _checkIsRefreshTokenExpired(
      tokensModel,
      serverTimestamp,
    );

    if (isRefreshExpired) {
      _resolveUnauthorized();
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
        emit(Authenticated(model.data));
      },
    );
  }

  Future<void> checkSecurityQuestionsApi() async {
    final result = await _repository.checkSecurityQuestions().run();
    result.fold(
      (failure) async {
        if (failure is UnauthorizedError) {
          final tokensModel = await getAuthTokens();
          emit(
            TokenRefreshRequired(currentRefreshToken: tokensModel.refreshToken),
          );
        } else {
          emit(SecurityQuestionsSetupRequired());
        }
      },
      (_) {
        emit(CheckedSecurityQuestions());
      },
    );
  }

  Future<void> _resolveUnauthorized() async {
    if (getIt.isRegistered<TokensModel>()) {
      await getIt.unregister<TokensModel>();
    }
    if (getIt.isRegistered<UserCredentialsModel>()) {
      await getIt.unregister<UserCredentialsModel>();
    }
    await getIt.get<FlutterSecureStorage>().deleteAll();
    emit(LoginRequired());
  }
}
