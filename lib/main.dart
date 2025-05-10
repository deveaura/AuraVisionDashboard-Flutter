import 'package:dio/dio.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:media_kit/media_kit.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/constants/api_urls.dart';
import 'core/constants/app_locals.dart';
import 'core/constants/app_preferences.dart';
import 'core/services/pusher_service.dart';
import 'core/utilities/globals.dart';
import 'shared/presentation/cubit/theme/theme_cubit.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  MediaKit.ensureInitialized();
  await EasyLocalization.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  await initSingletons();
  EasyLocalization.logger.enableBuildModes = [];
  runApp(
    EasyLocalization(
      supportedLocales: const [AppLocals.englishLocal, AppLocals.arabicLocal],
      path: 'assets/translations',
      startLocale: AppLocals.englishLocal,
      fallbackLocale: AppLocals.arabicLocal,
      child: const App(),
    ),
  );
}

Future<void> initSingletons() async {
  if (!getIt.isRegistered<FlutterSecureStorage>()) {
    getIt.registerSingleton(
      FlutterSecureStorage(
        aOptions: const AndroidOptions(encryptedSharedPreferences: true),
      ),
    );
  }
  if (!getIt.isRegistered<SharedPreferencesWithCache>()) {
    getIt.registerSingleton(
      await SharedPreferencesWithCache.create(
        cacheOptions: SharedPreferencesWithCacheOptions(
          allowList: AppPreferences.allowedList.toSet(),
        ),
      ),
    );
  }
  if (!getIt.isRegistered<PusherService>()) {
    getIt.registerSingletonAsync(() async => await PusherService.init());
  }
  if (!getIt.isRegistered<ThemeCubit>()) {
    getIt.registerSingleton(await ThemeCubit.init());
  }
  if (!getIt.isRegistered<Dio>()) {
    getIt.registerSingleton(_newDioInstance());
  }
}

Dio _newDioInstance() {
  final dio = Dio(
    BaseOptions(
      baseUrl: ApiUrls.baseApiUrl,
      validateStatus: (status) {
        if (status == 200 || status == 201) {
          return true;
        } else {
          return false;
        }
      },
    ),
  );
  if (kDebugMode) {
    dio.interceptors.add(
      PrettyDioLogger(
        requestHeader: true,
        requestBody: true,
        // responseBody: false,
        enabled: true,
        filter: (options, args) {
          // don't print requests with uris containing '/posts'
          // if (options.path.contains('/posts')) {
          //   return false;
          // }

          // don't print responses with unit8 list data
          return !args.isResponse || !args.hasUint8ListData;
        },
      ),
    );
  }
  return dio;
}
