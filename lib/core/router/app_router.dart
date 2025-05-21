import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:go_router/go_router.dart';

import '../../features/authentication/authentication.dart';
import '../../features/authentication/data/repositories/security_questions_repository.dart';
import '../../features/cameras/cameras.dart';
import '../../features/campus_areas/campus_areas.dart';
import '../../features/home/home.dart';
import '../../features/users/users.dart';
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
          return BlocProvider(
            create: (context) => SplashCubit(),
            child: const SplashScreenPage(),
          );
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
          final repo = SecurityQuestionsRepository();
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
