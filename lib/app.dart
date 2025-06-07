import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/utilities/globals.dart';
import 'core/utilities/preload_assets.dart';
import 'features/token_management/presentation/cubit/token_management_cubit.dart';
import 'shared/presentation/cubit/theme/theme_cubit.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: getIt.get<ThemeCubit>()),
        BlocProvider(create: (context) => TokenManagementCubit()),
      ],
      child: FutureBuilder(
        future: PreloadAssets.init(context),
        builder:
            (context, snapshot) => ScreenUtilInit(
              designSize: const Size(1280, 720),
              fontSizeResolver: FontSizeResolvers.height,
              child: BlocBuilder<ThemeCubit, ThemeState>(
                builder:
                    (context, themeState) => MaterialApp.router(
                      debugShowCheckedModeBanner: false,
                      localizationsDelegates: context.localizationDelegates,
                      supportedLocales: context.supportedLocales,
                      locale: context.locale,
                      theme: AppTheme.lightTheme(context.locale),
                      darkTheme: AppTheme.darkTheme(context.locale),
                      themeMode: themeState.themeMode,
                      routerConfig: AppRouter.goRouter,
                    ),
              ),
            ),
      ),
    );
  }
}
