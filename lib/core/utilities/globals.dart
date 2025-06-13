import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:intl/intl.dart';

import '../../shared/data/models/user_credentials_model.dart';
import '../../shared/data/models/tokens_model.dart';
import '../constants/app_preferences.dart';
import '../constants/app_strings.dart';

final getIt = GetIt.instance;

Future<TokensModel> getAuthTokens() async {
  final storage = getIt.get<FlutterSecureStorage>();
  final tokensJson = await storage.read(key: EncryptedPreferences.tokens);
  if (tokensJson == null) {
    throw Exception(
      "TokensModel from Flutter Secure Storage returned a null value",
    );
  }
  return TokensModel.fromJson(tokensJson);
}

Future<UserCredentialsModel> getUserCredentials() async {
  final storage = getIt.get<FlutterSecureStorage>();
  final tokensJson = await storage.read(key: EncryptedPreferences.tokens);
  if (tokensJson == null) {
    throw Exception(
      "TokensModel from Flutter Secure Storage returned a null value",
    );
  }
  return UserCredentialsModel.fromJson(tokensJson);
}

/// Extension providing utility methods for state checks.
extension StateCheckExtension<StateType> on StateType {
  /// Checks if this state object satisfies at least one of the conditions
  /// specified in the [stateChecks] list.
  ///
  /// Useful for simplifying `buildWhen` or `listenWhen` conditions in BLoC/Cubit.
  ///
  /// Example:
  /// ```dart
  /// listenWhen: (previous, current) => current.isAnyOf([
  ///   (state) => state is Success,
  ///   (state) => state is SpecificError,
  /// ]),
  /// ```
  bool isAnyOf(List<bool Function(StateType state)> stateChecks) {
    // 'this' refers to the currentState object the method is called on
    return stateChecks.any((check) => check(this));
  }
}

String formatPrice(var price) {
  if (price is String) {
    price = double.parse(price);
  }
  return NumberFormat('#,##0.##', 'en_US').format(price);
}

String formatDate(DateTime date) {
  return DateFormat('dd-MM-y', 'en_US').format(date);
}

String formatDateTime(DateTime date) {
  return DateFormat.yMd().add_jm().format(date);
}

void closeApp() {
  if (Platform.isAndroid) {
    SystemNavigator.pop(); // graceful on Android
  } else if (Platform.isIOS) {
    // iOS forbids quitting; only do this if you really understand the risk
    exit(0);
  } else {
    // desktop or other platforms
    exit(0);
  }
}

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
