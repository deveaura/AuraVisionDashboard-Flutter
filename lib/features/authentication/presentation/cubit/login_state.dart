part of 'login_cubit.dart';

enum LoginStatus {
  initial,
  toggleRememberMe,
  sendingLoginRequest,
  loginSuccess,
  sendingFcmToken,
  fcmTokenSent,
  error,
}

final class LoginState extends BaseCubitState {
  final LoginStatus status;
  final bool rememberMe;
  final String? message;
  const LoginState(this.status, {this.rememberMe = false, this.message});

  LoginState copyWith({
    LoginStatus? status,
    bool? rememberMe,
    String? message,
  }) {
    return LoginState(
      status ?? this.status,
      rememberMe: rememberMe ?? this.rememberMe,
      message: message ?? this.message,
    );
  }

  @override
  List<Object?> get props => [status, rememberMe, message];
}
