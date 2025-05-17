import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';

import '../../../../../core/constants/app_strings.dart';
import '../../../../../core/utilities/failure.dart';
import '../../../data/models/security_questions/answer_model.dart';
import '../../../data/models/security_questions/question_model.dart';
import '../../../data/repositories/security_questions_repository.dart';

part 'forgot_password_state.dart';

class ForgotPasswordCubit extends Cubit<ForgotPasswordState> {
  ForgotPasswordCubit() : super(const ForgotPasswordState());

  final _repository = SecurityQuestionsRepository();
  final formKey = GlobalKey<FormBuilderState>();

  String? passwordValidator(String? value) {
    if (value == null || value.isEmpty) {
      return AppStrings.errorEmpty;
    }
    if (value.length < 8) {
      return AppStrings.passwordMinLengthError;
    }
    if (!RegExp(r'.*[A-Z].*').hasMatch(value)) {
      return AppStrings.passwordUpperCaseError;
    }
    if (!RegExp(r'.*[a-z].*').hasMatch(value)) {
      return AppStrings.passwordLowerCaseError;
    }
    if (!RegExp(r'.*[0-9].*').hasMatch(value)) {
      return AppStrings.passwordDigitError;
    }
    if (!RegExp(r'.*[\!\@\#\$\%\^\&\*\.].*').hasMatch(value)) {
      return AppStrings.passwordSpecialError;
    }
    return null; // all good
  }

  String? confirmPasswordValidator(String? value) {
    final newPassword =
        formKey.currentState?.value[AppStrings.newPassword] ?? "";
    if (value != newPassword) return AppStrings.passwordNotMatch;
    return null; // all good
  }

  Future<void> loadUserQuestions() async {
    emit(state.copyWith(status: ForgotPasswordStatus.loadingQuestions));
    // Validate username input
    final username =
        formKey.currentState?.fields[AppStrings.username]?.value as String?;
    if (username == null || username.isEmpty) {
      emit(
        state.copyWith(
          status: ForgotPasswordStatus.error,
          message: 'Username is required',
        ),
      );
      return;
    }
    final result =
        await _repository.getUserSecurityQuestions(username: username).run();
    result.fold(
      (failure) {
        final String errorMessage;
        if (failure is NotFoundError) {
          errorMessage = AppStrings.usernameNotFound;
        } else {
          errorMessage = failure.toString();
        }
        emit(
          state.copyWith(
            status: ForgotPasswordStatus.error,
            message: errorMessage,
          ),
        );
      },
      (model) => emit(
        state.copyWith(
          status: ForgotPasswordStatus.questionsLoaded,
          username: username,
          questions: model.questions,
        ),
      ),
    );
  }

  Future<void> submitAnswers() async {
    if (!(formKey.currentState?.saveAndValidate() ?? false)) return;
    emit(state.copyWith(status: ForgotPasswordStatus.submittingAnswers));
    final values = formKey.currentState!.value;
    final password = values[AppStrings.newPassword] as String;
    final passwordConfirmation = values[AppStrings.confirmPassword] as String;
    final answers = List.generate(
      state.questions.length,
      (i) => AnswerModel(
        questionsId: (state.questions[i]).id,
        answer: values['answer${i + 1}'] as String,
      ),
    );
    final result =
        await _repository
            .answerUserSecurityQuestions(
              username: state.username,
              password: password,
              passwordConfirmation: passwordConfirmation,
              answers: answers,
            )
            .run();
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: ForgotPasswordStatus.error,
          message: failure.toString(),
        ),
      ),
      (_) => emit(state.copyWith(status: ForgotPasswordStatus.success)),
    );
  }
}
