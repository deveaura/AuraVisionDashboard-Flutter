part of 'security_questions_cubit.dart';

enum SecurityQuestionsStatus {
  initial,
  loadingQuestions,
  questionsLoaded,
  submittingAnswers,
  success,
  error,
}

final class SecurityQuestionsState extends Equatable {
  final SecurityQuestionsStatus status;
  final List<QuestionModel> questions;
  final Map<int, QuestionModel?> selectedQuestions;
  final String? message;

  const SecurityQuestionsState({
    this.status = SecurityQuestionsStatus.initial,
    this.questions = const [],
    this.selectedQuestions = const {1: null, 2: null, 3: null},
    this.message,
  });

  SecurityQuestionsState copyWith({
    SecurityQuestionsStatus? status,
    List<QuestionModel>? questions,
    Map<int, QuestionModel?>? selectedQuestions,
    String? message,
  }) {
    return SecurityQuestionsState(
      status: status ?? this.status,
      questions: questions ?? this.questions,
      selectedQuestions: selectedQuestions ?? this.selectedQuestions,
      message: message ?? this.message,
    );
  }

  @override
  List<Object?> get props => [status, questions, selectedQuestions, message];
}
