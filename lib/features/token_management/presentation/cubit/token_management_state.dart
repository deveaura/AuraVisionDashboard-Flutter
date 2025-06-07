part of 'token_management_cubit.dart';

@immutable
sealed class TokenManagementState extends Equatable {
  @override
  List<Object> get props => [];
}

final class InitialState extends TokenManagementState {}

final class NoServerConnection extends TokenManagementState {}

final class ServerConnected extends TokenManagementState {
  final DateTime timestamp;

  ServerConnected({required this.timestamp});

  @override
  List<Object> get props => [timestamp, ...super.props];
}

final class SecurityQuestionsSetupRequired extends TokenManagementState {}

final class CheckedSecurityQuestions extends TokenManagementState {}

final class TokenRefreshRequired extends TokenManagementState {
  final String currentRefreshToken;

  TokenRefreshRequired({required this.currentRefreshToken});

  @override
  List<Object> get props => [currentRefreshToken, ...super.props];
}

final class Authenticated extends TokenManagementState {
  final TokensModel tokensModel;

  Authenticated(this.tokensModel);

  @override
  List<Object> get props => [tokensModel, ...super.props];
}

final class LoginRequired extends TokenManagementState {}

final class TokenRefreshFailed extends TokenManagementState {
  final String message;

  TokenRefreshFailed(this.message);

  @override
  List<Object> get props => [message, ...super.props];
}

final class FormatError extends TokenManagementState {
  final String message;

  FormatError(this.message);

  @override
  List<Object> get props => [message, ...super.props];
}
