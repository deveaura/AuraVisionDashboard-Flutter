import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../features/authentication/authentication.dart';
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
      /*ShellRoute(
        builder:
            (context, state, child) => QuitOnDoubleBack(
              child: MultiBlocProvider(
                providers: [
                  BlocProvider(create: (context) => HomeCubit()),
                  BlocProvider(create: (context) => ViolationsCubit()),
                  BlocProvider(create: (context) => CamerasCubit()),
                  BlocProvider(create: (context) => ProcessedViolationsCubit()),
                  BlocProvider(create: (context) => ProfileCubit()),
                ],
                child: child,
              ),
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
                path: AppRoutes.createViolation,
                name: AppRoutes.createViolation,
                pageBuilder: TransitionFactory.fadingPageBuilder(
                  child: BlocProvider(
                    create: (context) => CreateViolationCubit(),
                    child: CreateViolationPage(),
                  ),
                ),
              ),
              GoRoute(
                path: AppRoutes.settings,
                name: AppRoutes.settings,
                pageBuilder: TransitionFactory.fadingPageBuilder(
                  child: BlocProvider(
                    create: (context) => SettingsCubit(),
                    child: SettingsPage(),
                  ),
                ),
              ),
              GoRoute(
                path: AppRoutes.notifications,
                name: AppRoutes.notifications,
                pageBuilder: TransitionFactory.fadingPageBuilder(
                  child: BlocProvider(
                    create: (context) => NotificationsCubit(),
                    child: NotificationsPage(),
                  ),
                ),
              ),
              GoRoute(
                path: AppRoutes.cameraFeed,
                name: AppRoutes.cameraFeed,
                pageBuilder: (context, state) {
                  return TransitionFactory.fadeTransitionPage(
                    state: state,
                    child: CameraFeedPage(
                      url: state.uri.queryParameters['camera_url']!,
                    ),
                  );
                },
                redirect: (context, state) {
                  final cameraUrl = state.uri.queryParameters['camera_url'];
                  if (cameraUrl == null) return '/';
                  return null;
                },
              ),
              GoRoute(
                path: AppRoutes.violationDetails,
                name: AppRoutes.violationDetails,
                pageBuilder: (context, state) {
                  return TransitionFactory.fadeTransitionPage(
                    state: state,
                    child: BlocProvider(
                      create:
                          (context) => ViolationDetailsCubit(
                            violation: state.extra as ViolationModel,
                          ),
                      child: ViolationDetailsPage(),
                    ),
                  );
                },
                redirect: (context, state) {
                  if (state.extra is! ViolationModel) return '/';
                  return null;
                },
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/${AppRoutes.barcodeScanner}',
        name: AppRoutes.barcodeScanner,
        builder: (context, state) {
          final data = state.extra as Map<String, Object>;
          final cameras =
              (data['cameras'] as List<Object>).cast<CameraDescription>();
          final studentsIds = data['students_info'] as List<String>;
          return BlocProvider(
            create:
                (context) => BarcodeScannerCubit(
                  cameras: cameras,
                  currentStudentId: studentsIds,
                ),
            child: BarcodeScannerPage(),
          );
        },
      ), */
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
