part of 'login_cubit.dart';

enum LoginStatus {
  initial,
  toggleRememberMe,
  sendingLoginRequest,
  loginSuccess,
  checkingSecurityQuestions,
  securityQuestionsChecked,
  securityQuestionsSetupRequired,
  loginError,
}

final class LoginState extends Equatable {
  final LoginStatus status;
  final String? message;
  const LoginState(this.status, {this.message});

  LoginState copyWith({LoginStatus? status, String? message}) {
    return LoginState(status ?? this.status, message: message ?? this.message);
  }

  @override
  List<Object?> get props => [status, message];
}
