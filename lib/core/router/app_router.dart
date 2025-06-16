import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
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
import '../../shared/presentation/cubit/user/user_cubit.dart';
import '../constants/app_routes.dart';
import '../utilities/dialog_page.dart';
import '../utilities/failure.dart';
import '../utilities/globals.dart';
import '../utilities/transition_factory.dart';

class AppRouter {
  static final _tokenManagementRepo = TokenManagementRepository();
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
      ),
      ShellRoute(
        builder:
            (context, state, child) => MultiBlocProvider(
              providers: [
                BlocProvider(create: (context) => HomeCubit()),
                BlocProvider(create: (context) => UserCubit()),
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
              GoRoute(
                name: AppRoutes.violationDetails,
                path: '${AppRoutes.violationDetails}/:violationId',
                pageBuilder: (context, state) {
                  final id = int.parse(state.pathParameters['violationId']!);
                  return DialogPage<void>(
                    name: AppRoutes.violationDetails,
                    builder:
                        (context) => BlocProvider(
                          create: (context) => ViolationDetailsCubit(),
                          child: ViolationDetailsPage(violationId: id),
                        ),
                  );
                },
                redirect: (BuildContext context, GoRouterState state) {
                  final idStr = state.pathParameters['violationId'];
                  // if it's null or can’t be parsed into an int, kick back to home
                  if (idStr == null || int.tryParse(idStr) == null) {
                    return '/';
                  }
                  // otherwise, let the route build normally
                  return null;
                },
              ),
            ],
          ),
        ],
      ),
    ],
    redirect: (context, state) async {
      // If route is splash screen, allow it right away
      if (state.uri == Uri.parse('/${AppRoutes.splashScreen}')) return null;

      bool isLoggedIn;
      try {
        isLoggedIn = (await getAuthTokens()).accessToken.isNotEmpty;
      } catch (e) {
        isLoggedIn = false;
      }
      final isInForgotPassword =
          state.uri ==
          Uri.parse('/${AppRoutes.login}/${AppRoutes.forgotPassword}');

      // If not logged in and is not on forgot password, redirect to login
      if (!isLoggedIn && !isInForgotPassword) {
        return '/${AppRoutes.login}';
      }

      // If not logged in and is on forgot password, allow it
      if (!isLoggedIn && isInForgotPassword) {
        return null;
      }

      final questionsPath = '/${AppRoutes.setupSecurityQuestions}';
      final result = await _tokenManagementRepo.checkSecurityQuestions().run();
      return result.fold<String?>(
        // If user did not setup their security questions, take them to that page
        (failure) {
          if (failure is UnauthorizedError) {
            return '/${AppRoutes.splashScreen}';
          } else if (state.uri != Uri.parse(questionsPath)) {
            return questionsPath;
          } else {
            return null;
          }
        },
        // Otherwise, allow routing to continue
        (success) {
          if (state.uri == Uri.parse(questionsPath)) {
            return '/';
          } else {
            return null;
          }
        },
      );
    },
  );
}
