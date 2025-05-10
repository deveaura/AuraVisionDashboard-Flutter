import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';
import 'package:local_auth/local_auth.dart';

import '../../../../core/constants/app_preferences.dart';
import '../../../../core/utilities/globals.dart';
import '../../../../shared/data/models/tokens_model.dart';
import '../../../../shared/data/models/channels_credentials_model.dart';
import '../../data/repositories/splash_repository.dart';

part 'splash_state.dart';

class SplashCubit extends Cubit<SplashState> {
  SplashCubit() : super(SplashInitial());

  final _repository = SplashRepository();
  final _storage = getIt.get<FlutterSecureStorage>();

  Future<void> checkConnectivity() async {
    final connection = InternetConnection.createInstance(
      checkInterval: const Duration(seconds: 3),
      customCheckOptions: [InternetCheckOption(uri: Uri.https('google.com'))],
      useDefaultOptions: false,
    );

    // Check if device has internes access
    await Future.delayed(const Duration(seconds: 2));
    final hasAccess = await connection.hasInternetAccess;
    if (!hasAccess) {
      emit(NoInternetAccess());
    } else {
      emit(InternetConnected());
    }
  }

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

    final tokensModel = TokensModel.fromJson(
      (await _storage.read(key: EncryptedPreferences.tokens))!,
    );

    // Check if access token didn't expire
    final isAccessExpired = _checkIsAccessTokenExpired(
      tokensModel,
      serverTimestamp,
    );

    if (!isAccessExpired) {
      await _registerSingletons(tokensModel);
      emit(AuthorizationGranted());
      return;
    }

    // Check if refresh token exists
    final doesRefreshTokenDataExist =
        (tokensModel.refreshToken != null &&
            tokensModel.refreshTokenExpiresAt != null);

    if (!doesRefreshTokenDataExist) {
      emit(LoginRequired());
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
      emit(
        TokenRefreshRequired(currentRefreshToken: tokensModel.refreshToken!),
      );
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
      isExpired = tokensModel.refreshTokenExpiresAt!.isBefore(serverTimestamp);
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
      (failure) {
        emit(TokenRefreshFailed(failure.toString()));
      },
      (model) async {
        await _registerSingletons(model.data);
        emit(AuthorizationGranted());
      },
    );
  }

  /// Register TokensModel and ChannelsCredentialsModel singletons for quick access to its data
  /// and store values on `flutter_secure_storage`.
  Future<void> _registerSingletons(TokensModel tokensModel) async {
    // Store newly fetch tokens data and register a singleton from them
    await _storage.write(
      key: EncryptedPreferences.tokens,
      value: tokensModel.toJson(),
    );

    if (!getIt.isRegistered<TokensModel>()) {
      getIt.registerSingleton(tokensModel);
    }

    // Fetch stored channels info and register a singleton from them
    final channelsModel = ChannelsCredentialsModel.fromJson(
      (await _storage.read(key: EncryptedPreferences.pusher))!,
    );

    if (!getIt.isRegistered<ChannelsCredentialsModel>()) {
      getIt.registerSingleton(channelsModel);
    }
  }

  Future<void> checkIfDeviceLockIsConfigured() async {
    final localAuth = LocalAuthentication();
    // Check if device has any security (biometrics or device credentials)
    final bool canAuthenticate = await localAuth.isDeviceSupported();
    if (!canAuthenticate) {
      // No security set up on device
      emit(DeviceLockNeeded());
    } else {
      emit(DeviceLockFound());
    }
  }
}
