import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../../../core/constants/app_preferences.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/utilities/globals.dart';
import '../../../../shared/presentation/cubit/base/base_cubit_state.dart';
import '../../../../shared/data/models/tokens_model.dart';
import '../../../../shared/data/models/channels_credentials_model.dart';
import '../../data/repositories/auth_repository.dart';

part 'login_state.dart';

class LoginCubit extends Cubit<LoginState> {
  LoginCubit() : super(LoginState(LoginStatus.initial));

  final _repository = AuthRepository();
  final _storage = getIt.get<FlutterSecureStorage>();

  final formKey = GlobalKey<FormBuilderState>();
  final usernameFocus = FocusNode();
  final passwordFocus = FocusNode();

  @override
  Future<void> close() {
    usernameFocus.dispose();
    passwordFocus.dispose();
    return super.close();
  }

  bool validateInput() {
    return formKey.currentState?.saveAndValidate() ?? false;
  }

  void toggleRememberMe() {
    emit(
      state.copyWith(
        status: LoginStatus.toggleRememberMe,
        rememberMe: !state.rememberMe,
      ),
    );
  }

  Future<void> loginApi() async {
    emit(state.copyWith(status: LoginStatus.sendingLoginRequest));
    final result =
        await _repository
            .login(
              username: formKey.currentState!.value[AppStrings.username],
              password: formKey.currentState!.value[AppStrings.password],
              rememberMe: state.rememberMe,
            )
            .run();
    result.fold(
      (failure) async {
        emit(
          state.copyWith(
            status: LoginStatus.error,
            message: failure.toString(),
          ),
        );
      },
      (model) async {
        await _registerSingletons(
          tokensModel: model.data.tokensModel,
          channelsModel: model.data.channelsModel,
        );
        if (state.rememberMe) {
          await _saveTokensInfo(model.data.tokensModel);
          await _saveChannelsCredentials(model.data.channelsModel);
        }
        emit(state.copyWith(status: LoginStatus.loginSuccess));
      },
    );
  }

  Future<void> _registerSingletons({
    required TokensModel tokensModel,
    required ChannelsCredentialsModel channelsModel,
  }) async {
    if (!getIt.isRegistered<ChannelsCredentialsModel>()) {
      getIt.registerSingleton(channelsModel);
    }
    if (!getIt.isRegistered<TokensModel>()) {
      getIt.registerSingleton(tokensModel);
    }
  }

  Future<void> _saveTokensInfo(TokensModel tokensModel) async {
    await _storage.write(
      key: EncryptedPreferences.tokens,
      value: tokensModel.toJson(),
    );
  }

  Future<void> _saveChannelsCredentials(
    ChannelsCredentialsModel userModel,
  ) async {
    await _storage.write(
      key: EncryptedPreferences.pusher,
      value: userModel.toJson(),
    );
  }
}
