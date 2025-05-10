part of 'splash_cubit.dart';

@immutable
sealed class SplashState extends Equatable {
  @override
  List<Object> get props => [];
}

final class SplashInitial extends SplashState {}

final class NoInternetAccess extends SplashState {}

final class InternetConnected extends SplashState {}

final class NoServerConnection extends SplashState {}

final class ServerConnected extends SplashState {
  final DateTime timestamp;

  ServerConnected({required this.timestamp});

  @override
  List<Object> get props => [timestamp, ...super.props];
}

final class TokenRefreshRequired extends SplashState {
  final String currentRefreshToken;

  TokenRefreshRequired({required this.currentRefreshToken});

  @override
  List<Object> get props => [currentRefreshToken, ...super.props];
}

final class AuthorizationGranted extends SplashState {}

final class LoginRequired extends SplashState {}

final class TokensRefreshed extends SplashState {
  final TokensModel tokensModel;

  TokensRefreshed(this.tokensModel);

  @override
  List<Object> get props => [tokensModel, ...super.props];
}

final class TokenRefreshFailed extends SplashState {
  final String message;

  TokenRefreshFailed(this.message);

  @override
  List<Object> get props => [message, ...super.props];
}

final class FormatError extends SplashState {
  final String message;

  FormatError(this.message);

  @override
  List<Object> get props => [message, ...super.props];
}

final class DeviceLockFound extends SplashState {}

final class DeviceLockNeeded extends SplashState {}
