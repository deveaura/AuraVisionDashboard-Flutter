part of 'forgot_password_cubit.dart';

enum ForgotPasswordStatus {
  initial,
  loadingQuestions,
  questionsLoaded,
  submittingAnswers,
  success,
  error,
}

final class ForgotPasswordState extends Equatable {
  final ForgotPasswordStatus status;
  final List<QuestionModel> questions;
  final String username;
  final String? message;

  const ForgotPasswordState({
    this.status = ForgotPasswordStatus.initial,
    this.questions = const [],
    this.username = "",
    this.message,
  });

  ForgotPasswordState copyWith({
    ForgotPasswordStatus? status,
    List<QuestionModel>? questions,
    String? username,
    String? message,
  }) {
    return ForgotPasswordState(
      status: status ?? this.status,
      questions: questions ?? this.questions,
      username: username ?? this.username,
      message: message ?? this.message,
    );
  }

  @override
  List<Object?> get props => [status, questions, username, message];
}
