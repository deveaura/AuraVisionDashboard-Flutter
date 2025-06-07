import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../../../../core/constants/app_preferences.dart';
import '../../../../../core/constants/app_strings.dart';
import '../../../../../core/utilities/failure.dart';
import '../../../../../core/utilities/globals.dart';
import '../../../../../shared/data/models/tokens_model.dart';
import '../../../../../shared/data/models/channels_credentials_model.dart';
import '../../../../token_management/data/repositories/token_management_repository.dart';
import '../../../data/repositories/auth_repository.dart';

part 'login_state.dart';

class LoginCubit extends Cubit<LoginState> {
  LoginCubit() : super(LoginState(LoginStatus.initial));

  final _repository = AuthRepository();
  final _authorizationRepository = TokenManagementRepository();
  final _storage = getIt.get<FlutterSecureStorage>();

  final formKey = GlobalKey<FormBuilderState>();

  bool validateInput() {
    return formKey.currentState?.saveAndValidate() ?? false;
  }

  void toggleRememberMe() {
    emit(state.copyWith(status: LoginStatus.toggleRememberMe));
  }

  Future<void> loginApi() async {
    emit(state.copyWith(status: LoginStatus.loading));
    final result =
        await _repository
            .login(
              username: formKey.currentState!.value[AppStrings.username],
              password: formKey.currentState!.value[AppStrings.password],
            )
            .run();
    result.fold(
      (failure) async {
        final String message;
        if (failure is UnauthorizedError) {
          message = AppStrings.credentialsIncorrect.tr();
        } else {
          message = failure.toString();
        }
        emit(state.copyWith(status: LoginStatus.loginError, message: message));
      },
      (model) async {
        await _saveTokensInfo(model.data.tokensModel);
        await _saveChannelsCredentials(model.data.channelsModel);
        emit(state.copyWith(status: LoginStatus.loginSuccess));
      },
    );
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

  Future<void> checkSecurityQuestionsApi() async {
    emit(state.copyWith(status: LoginStatus.loading));
    final result =
        await _authorizationRepository.checkSecurityQuestions().run();
    result.fold(
      (failure) {
        emit(
          state.copyWith(
            status: LoginStatus.securityQuestionsSetupRequired,
            message: failure.toString(),
          ),
        );
      },
      (success) {
        emit(state.copyWith(status: LoginStatus.securityQuestionsChecked));
      },
    );
  }
}
