import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:go_router/go_router.dart';

import '../../features/authentication/authentication.dart';
import '../../features/cameras/cameras.dart';
import '../../features/campus_areas/campus_areas.dart';
import '../../features/logs/logs.dart';
import '../../features/statistics/statistics.dart';
import '../../features/token_management/token_management.dart';
import '../../features/token_management/data/repositories/token_management_repository.dart';
import '../../features/home/home.dart';
import '../../features/users/users.dart';
import '../../features/violations/violations.dart';
import '../constants/app_preferences.dart';
import '../constants/app_routes.dart';
import '../utilities/globals.dart';
import '../utilities/transition_factory.dart';

class AppRouter {
  static final _storage = getIt.get<FlutterSecureStorage>();

  static final goRouter = GoRouter(
    initialLocation: '/${AppRoutes.splashScreen}',
    routes: <RouteBase>[
      GoRoute(
        path: '/${AppRoutes.splashScreen}',
        name: AppRoutes.splashScreen,
        builder: (context, state) {
          return const TokenManagementWidget();
        },
      ),
      GoRoute(
        path: '/${AppRoutes.login}',
        name: AppRoutes.login,
        pageBuilder: TransitionFactory.fadingPageBuilder(
          child: BlocProvider(
            create: (context) => LoginCubit(),
            child: LoginPage(),
          ),
        ),
        routes: [
          GoRoute(
            path: AppRoutes.forgotPassword,
            name: AppRoutes.forgotPassword,
            pageBuilder: TransitionFactory.fadingPageBuilder(
              child: BlocProvider(
                create: (context) => ForgotPasswordCubit(),
                child: ForgotPasswordPage(),
              ),
            ),
          ),
        ],
      ),
      GoRoute(
        path: '/${AppRoutes.setupSecurityQuestions}',
        name: AppRoutes.setupSecurityQuestions,
        pageBuilder: TransitionFactory.fadingPageBuilder(
          child: BlocProvider(
            create: (context) => SecurityQuestionsCubit(),
            child: SecurityQuestionsPage(),
          ),
        ),
        redirect: (context, state) async {
          final repo = TokenManagementRepository();
          final result = await repo.checkSecurityQuestions().run();
          return result.fold(
            (failure) => null,
            (success) => '/${AppRoutes.splashScreen}',
          );
        },
      ),
      ShellRoute(
        builder:
            (context, state, child) => MultiBlocProvider(
              providers: [
                BlocProvider(create: (context) => HomeCubit()),
                BlocProvider(create: (context) => CampusAreasCubit()),
                BlocProvider(create: (context) => CamerasCubit()),
                BlocProvider(create: (context) => UsersCubit()),
                BlocProvider(create: (context) => ViolationsCubit()),
                BlocProvider(create: (context) => LogsCubit()),
                BlocProvider(create: (context) => StatisticsCubit()),
              ],
              child: child,
            ),
        routes: [
          GoRoute(
            path: '/',
            name: AppRoutes.home,
            pageBuilder: TransitionFactory.fadingPageBuilder(
              child: const HomePage(),
            ),
            routes: [
              GoRoute(
                path: AppRoutes.userDetails,
                name: AppRoutes.userDetails,
                pageBuilder:
                    (context, state) => TransitionFactory.fadeTransitionPage(
                      state: state,
                      child: Builder(
                        builder: (context) {
                          final parameters = state.uri.queryParameters;
                          final userIdStr = parameters['user_id'];
                          final modeStr = parameters['mode'];
                          final UserDetailsMode mode;
                          if (modeStr == 'viewing') {
                            mode = UserDetailsMode.viewing;
                          } else if (modeStr == 'adding') {
                            mode = UserDetailsMode.adding;
                          } else if (modeStr == 'editing') {
                            mode = UserDetailsMode.editing;
                          } else {
                            throw Exception('Invalid mode');
                          }
                          return BlocProvider(
                            create: (context) => UserDetailsCubit(mode: mode),
                            child: UserDetailsPage(
                              userId: int.tryParse(userIdStr ?? ""),
                            ),
                          );
                        },
                      ),
                    ),
                redirect: (context, state) {
                  final parameters = state.uri.queryParameters;
                  final userIdStr = parameters['user_id'];
                  final modeStr = parameters['mode'];

                  if (modeStr == null) return '/';

                  final isModeValid = [
                    "adding",
                    "editing",
                    "viewing",
                  ].contains(modeStr);

                  if (!isModeValid) return '/';

                  if (modeStr == "adding") return null;

                  if (userIdStr != null) {
                    if (int.tryParse(userIdStr) != null) return null;
                  }

                  return '/';
                },
              ),
            ],
          ),
        ],
      ),
    ],
    redirect: (context, state) async {
      final isLoggedIn =
          (await _storage.read(key: EncryptedPreferences.tokens))?.isNotEmpty ??
          false;
      final isLoggingIn = state.uri == Uri.parse('/${AppRoutes.login}');
      final isInForgotPassword =
          state.uri ==
          Uri.parse('/${AppRoutes.login}/${AppRoutes.forgotPassword}');

      // If not logged in and not on login page, redirect to login
      if (!isLoggedIn && !isLoggingIn && !isInForgotPassword) {
        return '/${AppRoutes.login}';
      }

      // If logged in and on login page, redirect to home
      if (isLoggedIn && isLoggingIn) {
        return '/';
      }

      // Allow the routing to continue
      return null;
    },
  );
}
