import 'package:dio/dio.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:go_router/go_router.dart';

import '../../shared/data/models/channels_credentials_model.dart';
import '../../shared/data/models/tokens_model.dart';
import '../constants/app_routes.dart';
import '../constants/app_strings.dart';
import 'globals.dart';

sealed class Failure {
  const Failure();

  @override
  String toString() => switch (this) {
    UnexpectedError() => AppStrings.unexpectedError.tr(),
    NetworkError() => AppStrings.networkError.tr(),
    DataParsingException() => AppStrings.dataParsingError.tr(),
    ServerError() => AppStrings.serverError.tr(),
    ForbiddenError() => AppStrings.forbiddenError.tr(),
    UnauthorizedError(message: final message) => message,
    NotAcceptable(message: final message) => message,
    UnprocessableContent(message: final message) => message,
    NotFoundError(message: final message) => message,
  };

  static Failure handleError(dynamic error) {
    if (error is DioException) {
      switch (error) {
        case DioException(
          type: DioExceptionType.connectionTimeout ||
              DioExceptionType.sendTimeout ||
              DioExceptionType.receiveTimeout ||
              DioExceptionType.connectionError,
        ):
          return const NetworkError();
        case DioException(
          type: DioExceptionType.badResponse,
          response: Response(statusCode: 401),
        ):
          return UnauthorizedError(error.response?.data['message']);
        case DioException(
          type: DioExceptionType.badResponse,
          response: Response(statusCode: 403),
        ):
          return ForbiddenError(error.response?.data['message']);
        case DioException(
          type: DioExceptionType.badResponse,
          response: Response(statusCode: 404),
        ):
          return NotFoundError(error.response?.data['message']);
        case DioException(
          type: DioExceptionType.badResponse,
          response: Response(statusCode: 406),
        ):
          return NotAcceptable(error.response?.data['message']);
        case DioException(
          type: DioExceptionType.badResponse,
          response: Response(statusCode: 422),
        ):
          return UnprocessableContent(error.response?.data['message']);
        case DioException(
          type: DioExceptionType.badResponse,
          response: Response(statusCode: 500),
        ):
          return const ServerError();
        default:
          return const UnexpectedError();
      }
    } else if (error is FormatException) {
      return const DataParsingException();
    }
    return const UnexpectedError();
  }

  Future<void> resolveUnauthorizedFailure(BuildContext context) async {
    if (this is UnauthorizedError) {
      if (!getIt.isRegistered<TokensModel>()) {
        await getIt.unregister<TokensModel>();
      }
      if (!getIt.isRegistered<ChannelsCredentialsModel>()) {
        await getIt.unregister<ChannelsCredentialsModel>();
      }
      await getIt.get<FlutterSecureStorage>().deleteAll();
      if (context.mounted) context.goNamed(AppRoutes.splashScreen);
    }
  }
}

class NetworkError extends Failure {
  const NetworkError();
}

class ForbiddenError extends Failure {
  final String message;
  const ForbiddenError(this.message);
}

class UnauthorizedError extends Failure {
  final String message;
  const UnauthorizedError(this.message);
}

class NotAcceptable extends Failure {
  final String message;
  const NotAcceptable(this.message);
}

class UnprocessableContent extends Failure {
  final String message;
  const UnprocessableContent(this.message);
}

class NotFoundError extends Failure {
  final String message;
  const NotFoundError(this.message);
}

class DataParsingException extends Failure {
  const DataParsingException();
}

class ServerError extends Failure {
  const ServerError();
}

class UnexpectedError extends Failure {
  const UnexpectedError();
}
