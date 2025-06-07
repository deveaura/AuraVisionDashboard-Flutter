import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/constants/app_routes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/utilities/globals.dart';
import '../../../../shared/presentation/widgets/error_dialog.dart';
import '../../../../shared/presentation/widgets/loading_dialog.dart';
import '../cubit/token_management_cubit.dart';

class TokenManagementWidget extends StatefulWidget {
  // Static flag to track if dialog is currently showing
  static bool _isShowing = false;

  static Future<void> show(BuildContext context, {Widget? child}) async {
    // Check if dialog is already showing
    if (_isShowing) {
      return;
    }

    _isShowing = true;

    try {
      await showDialog(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) {
          return TokenManagementWidget(child: child ?? LoadingDialog());
        },
      );
    } finally {
      // Reset flag when dialog is dismissed
      _isShowing = false;
    }
  }

  // Static method to check if dialog is currently visible
  static bool get isShowing => _isShowing;

  final Widget? child;
  const TokenManagementWidget({super.key, this.child});

  @override
  State<TokenManagementWidget> createState() => _TokenManagementWidgetState();
}

class _TokenManagementWidgetState extends State<TokenManagementWidget> {
  late final TokenManagementCubit cubit;
  @override
  void initState() {
    super.initState();
    cubit = context.read<TokenManagementCubit>();
    cubit.initialize();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<TokenManagementCubit, TokenManagementState>(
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
        } else if (state is Authenticated) {
          cubit.checkSecurityQuestionsApi();
        } else if (state is SecurityQuestionsSetupRequired) {
          context.goNamed(AppRoutes.setupSecurityQuestions);
        } else if (state is CheckedSecurityQuestions) {
          if (widget.child == null) {
            context.goNamed(AppRoutes.home);
          } else {
            context.pop();
          }
        }
      },
      child:
          widget.child ??
          Scaffold(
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
