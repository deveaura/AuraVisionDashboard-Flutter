import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/constants/app_routes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_styles.dart';
import '../../../../shared/presentation/widgets/app_toast.dart';
import '../../../../shared/presentation/widgets/custom_material_button.dart';
import '../../../../shared/presentation/widgets/custom_text_form_field.dart';
import '../../authentication.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  late final LoginCubit cubit;
  final usernameFocus = FocusNode();
  final passwordFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    cubit = BlocProvider.of<LoginCubit>(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SizedBox(
          width: double.infinity,
          child: SingleChildScrollView(
            child: Column(
              children: [
                80.verticalSpace,
                Image.asset(
                  (Theme.of(context).brightness == Brightness.light)
                      ? RasterAsset.appLogoLight
                      : RasterAsset.appLogoDark,
                  height: 100.h,
                ),
                70.verticalSpace,
                Text(
                  AppStrings.welcomeBack,
                  textAlign: TextAlign.center,
                  style: AppStyles.f23w700.copyWith(
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ).tr(),
                30.verticalSpace,
                ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: 350.w),
                  child: Column(
                    children: [
                      _buildFormBuilder(context),
                      18.verticalSpace,
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          _buildForgotPasswordButton(context),
                          10.horizontalSpace,
                        ],
                      ),
                    ],
                  ),
                ),
                50.verticalSpace,
                _buildLoginButton(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildForgotPasswordButton(BuildContext context) {
    return TextButton(
      onPressed: () => context.goNamed(AppRoutes.forgotPassword),
      style: ButtonStyle(
        visualDensity: VisualDensity.compact,
        padding: WidgetStatePropertyAll(
          EdgeInsets.symmetric(horizontal: 10.sp, vertical: 5.sp),
        ),
      ),
      child:
          Text(
            AppStrings.forgotPassword,
            style: AppStyles.f16w400.copyWith(
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ).tr(),
    );
  }

  Widget _buildFormBuilder(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: AutofillGroup(
        child: FormBuilder(
          key: cubit.formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildUsernameField(context),
              20.verticalSpace,
              _buildPasswordField(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildUsernameField(BuildContext context) {
    return CustomTextFormField(
      label: AppStrings.username,
      prefixIcon: ScalableAsset.person,
      focusNode: usernameFocus,
      autofillHints: const [AutofillHints.username],
      validator: FormBuilderValidators.required(
        errorText: AppStrings.errorEmpty.tr(),
      ),
      keyboardType: TextInputType.name,
      onSubmitted: (_) {
        FocusScope.of(context).requestFocus(passwordFocus);
      },
    );
  }

  Widget _buildPasswordField(BuildContext context) {
    return CustomTextFormField(
      label: AppStrings.password,
      prefixIcon: ScalableAsset.lock,
      focusNode: passwordFocus,
      autofillHints: const [AutofillHints.password],
      validator: FormBuilderValidators.required(
        errorText: AppStrings.errorEmpty.tr(),
      ),
      obscureText: true,
      onSubmitted: (_) => _loginPressed(),
    );
  }

  Widget _buildLoginButton() {
    return BlocConsumer<LoginCubit, LoginState>(
      buildWhen: (_, current) => current.status != LoginStatus.toggleRememberMe,
      builder: (context, state) {
        return CustomMaterialButton(
          onPressed: _loginPressed,
          height: 62,
          padding: EdgeInsets.symmetric(horizontal: 70.sp),
          borderRadius: 20.r,
          fillColor: Theme.of(context).colorScheme.onSurface,
          label: AppStrings.login,
          labelStyle: AppStyles.f23w700.copyWith(
            color: Theme.of(context).colorScheme.surface,
          ),
          isLoading: (state.status == LoginStatus.loading),
        );
      },
      listenWhen:
          (_, current) => [
            LoginStatus.loginError,
            LoginStatus.loginSuccess,
            LoginStatus.securityQuestionsChecked,
            LoginStatus.securityQuestionsSetupRequired,
          ].contains(current.status),
      listener: (context, state) {
        if (state.status == LoginStatus.loginSuccess) {
          cubit.checkSecurityQuestionsApi();
        } else if (state.status == LoginStatus.loginError) {
          AppToast.show(
            context: context,
            type: AppToastType.error,
            title: AppStrings.errorOccurred,
            description: state.message ?? '',
          );
        } else if (state.status == LoginStatus.securityQuestionsSetupRequired) {
          context.goNamed(AppRoutes.setupSecurityQuestions);
        } else if (state.status == LoginStatus.securityQuestionsChecked) {
          context.goNamed(AppRoutes.home);
        }
      },
    );
  }

  Future<void> _loginPressed() async {
    var isSuccess = cubit.validateInput();
    if (isSuccess) await cubit.loginApi();
  }
}
