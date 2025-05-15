import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../features/authentication/authentication.dart';
import '../../features/home/home.dart';
import '../../features/home/presentation/pages/home_page.dart';
import '../../features/splash_screen/splash_screen.dart';
import '../constants/app_routes.dart';
import '../utilities/transition_factory.dart';

class AppRouter {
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
            child: const LoginPage(),
          ),
        ),
      ),
      ShellRoute(
        builder:
            (context, state, child) => MultiBlocProvider(
              providers: [BlocProvider(create: (context) => HomeCubit())],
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
    // redirect: (context, state) {
    //   final isLoggedIn =
    //       _pref.getString(AppPreferences.token)?.isNotEmpty ?? false;
    //   final isLoggingIn = state.uri == Uri.parse('/login');

    //   // If not logged in and not on login page, redirect to login
    //   if (!isLoggedIn && !isLoggingIn) {
    //     return '/${AppRoutes.login}';
    //   }

    //   // If logged in and on login page, redirect to home
    //   if (isLoggedIn && isLoggingIn) {
    //     return '/';
    //   }

    //   // Allow the routing to continue
    //   return null;
    // },
  );
}
