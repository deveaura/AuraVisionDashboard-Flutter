import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/constants/app_routes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/utilities/globals.dart';
import '../../../../shared/presentation/widgets/error_dialog.dart';
import '../cubit/splash_screen/splash_cubit.dart';

class SplashScreenPage extends StatefulWidget {
  const SplashScreenPage({super.key});

  @override
  State<SplashScreenPage> createState() => _SplashScreenPageState();
}

class _SplashScreenPageState extends State<SplashScreenPage> {
  late final SplashCubit cubit;
  @override
  void initState() {
    super.initState();
    cubit = context.read<SplashCubit>();
    cubit.initialize();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<SplashCubit, SplashState>(
      listener: (context, state) {
        if (state is NoServerConnection) {
          ErrorDialog.show(
            context,
            description: AppStrings.serverConnectionError,
            actionButtonText: AppStrings.retry,
            onActionButtonPressed: () {
              cubit.checkServerConnection();
              context.pop();
            },
          );
        } else if (state is ServerConnected) {
          cubit.checkAuthorizationStatus(serverTimestamp: state.timestamp);
        } else if (state is LoginRequired) {
          context.goNamed(AppRoutes.login);
        } else if (state is TokenRefreshRequired) {
          cubit.refreshTokensApi(
            currentRefreshToken: state.currentRefreshToken,
          );
        } else if (state is TokenRefreshFailed) {
          ErrorDialog.show(
            context,
            title: AppStrings.sessionExpired,
            description: AppStrings.youHaveToLoginAgain,
            actionButtonText: AppStrings.login,
            onActionButtonPressed: () {
              context.goNamed(AppRoutes.login);
            },
          );
        } else if (state is FormatError) {
          ErrorDialog.show(
            context,
            description: AppStrings.contactTechnicalSupport,
            actionButtonText: AppStrings.close,
            onActionButtonPressed: () {
              // Close Flutter app completely, since this would be a fatal error
              closeApp();
            },
          );
        } else if (state is AuthorizationGranted) {
          cubit.checkSecurityQuestionsApi();
        } else if (state is SecurityQuestionsSetupRequired) {
          context.goNamed(AppRoutes.setupSecurityQuestions);
        } else if (state is CheckedSecurityQuestions) {
          context.goNamed(AppRoutes.home);
        }
      },
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        body: Container(
          alignment: Alignment.center,
          child: Image.asset(
            (Theme.of(context).brightness == Brightness.light)
                ? RasterAsset.appLogoLight
                : RasterAsset.appLogoDark,
            width: 221.w,
          ),
        ),
      ),
    );
  }
}
