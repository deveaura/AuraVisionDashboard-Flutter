import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';

import '../../../data/models/security_questions/answer_model.dart';
import '../../../data/models/security_questions/question_model.dart';
import '../../../data/repositories/security_questions_repository.dart';

part 'security_questions_state.dart';

class SecurityQuestionsCubit extends Cubit<SecurityQuestionsState> {
  SecurityQuestionsCubit() : super(const SecurityQuestionsState());

  final _repository = SecurityQuestionsRepository();
  final formKey = GlobalKey<FormBuilderState>();

  Future<void> init(BuildContext context) async {
    await loadQuestions(context);
  }

  Future<void> loadQuestions(BuildContext context) async {
    emit(state.copyWith(status: SecurityQuestionsStatus.loadingQuestions));
    final result = await _repository.getAvailableSecurityQuestions().run();
    result.fold(
      (failure) {
        final errorMessage = failure.resolve(context);
        emit(
          state.copyWith(
            status: SecurityQuestionsStatus.error,
            message: errorMessage,
          ),
        );
      },
      (model) => emit(
        state.copyWith(
          status: SecurityQuestionsStatus.questionsLoaded,
          questions: model.questions,
        ),
      ),
    );
  }

  void selectQuestion(int index, QuestionModel? question) {
    final updated = Map<int, QuestionModel?>.from(state.selectedQuestions);
    updated[index] = question;
    emit(state.copyWith(selectedQuestions: updated));
  }

  Future<void> submitAnswers(BuildContext context) async {
    if (!(formKey.currentState?.saveAndValidate() ?? false)) return;
    emit(state.copyWith(status: SecurityQuestionsStatus.submittingAnswers));
    final values = formKey.currentState!.value;
    final answers = List.generate(
      3,
      (i) => AnswerModel(
        questionsId: (values['question${i + 1}'] as QuestionModel).id,
        answer: values['answer${i + 1}'] as String,
      ),
    );
    final result =
        await _repository.setupSecurityQuestions(answers: answers).run();
    result.fold(
      (failure) {
        final errorMessage = failure.resolve(context);
        emit(
          state.copyWith(
            status: SecurityQuestionsStatus.error,
            message: errorMessage,
          ),
        );
      },
      (success) {
        emit(state.copyWith(status: SecurityQuestionsStatus.success));
      },
    );
  }
}
