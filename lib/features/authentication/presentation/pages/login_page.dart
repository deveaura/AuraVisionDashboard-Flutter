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
import '../../../../core/utilities/globals.dart';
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
                        children: [
                          10.horizontalSpace,
                          _buildRememberMeButton(context),
                        ],
                      ),
                    ],
                  ),
                ),
                50.verticalSpace,
                _loginButton(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRememberMeButton(BuildContext context) {
    return TextButton(
      onPressed: () => cubit.toggleRememberMe(),
      style: ButtonStyle(
        visualDensity: VisualDensity.compact,
        padding: WidgetStatePropertyAll(
          EdgeInsets.symmetric(horizontal: 10.sp, vertical: 5.sp),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          BlocBuilder<LoginCubit, LoginState>(
            buildWhen:
                (_, current) => current.status == LoginStatus.toggleRememberMe,
            builder: (context, state) {
              return Checkbox(
                value: state.rememberMe,
                onChanged: (_) => cubit.toggleRememberMe(),
              );
            },
          ),
          Text(
            AppStrings.rememberMe,
            style: AppStyles.f18w400.copyWith(
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ).tr(),
        ],
      ),
    );
  }

  Widget _buildFormBuilder(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: FormBuilder(
        key: cubit.formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _usernameField(context),
            20.verticalSpace,
            _passwordField(context),
          ],
        ),
      ),
    );
  }

  Widget _usernameField(BuildContext context) {
    return CustomTextFormField(
      label: AppStrings.username,
      prefixIcon: ScalableAsset.person,
      focusNode: cubit.usernameFocus,
      validator: FormBuilderValidators.required(
        errorText: AppStrings.errorEmpty.tr(),
      ),
      keyboardType: TextInputType.name,
      onSubmitted: (_) {
        FocusScope.of(context).requestFocus(cubit.passwordFocus);
      },
    );
  }

  Widget _passwordField(BuildContext context) {
    return CustomTextFormField(
      label: AppStrings.password,
      prefixIcon: ScalableAsset.lock,
      focusNode: cubit.passwordFocus,
      validator: FormBuilderValidators.required(
        errorText: AppStrings.errorEmpty.tr(),
      ),
      obscureText: true,
      onSubmitted: (_) async => await _loginPressed(),
    );
  }

  Widget _loginButton() {
    return BlocConsumer<LoginCubit, LoginState>(
      buildWhen:
          (_, current) => current.isAnyOf([
            (state) => state.status == LoginStatus.sendingLoginRequest,
            (state) => state.status == LoginStatus.loginSuccess,
            (state) => state.status == LoginStatus.error,
          ]),

      builder: (context, state) {
        return CustomMaterialButton(
          onPressed: () async => await _loginPressed(),
          height: 62,
          padding: EdgeInsets.symmetric(horizontal: 70.sp),
          borderRadius: 20.r,
          fillColor: Theme.of(context).colorScheme.onSurface,
          label: AppStrings.login,
          labelStyle: AppStyles.f23w700.copyWith(
            color: Theme.of(context).colorScheme.surface,
          ),
          isLoading: (state.status == LoginStatus.sendingLoginRequest),
        );
      },
      listenWhen:
          (_, current) => current.isAnyOf([
            (state) => state.status == LoginStatus.error,
            (state) => state.status == LoginStatus.loginSuccess,
            (state) => state.status == LoginStatus.fcmTokenSent,
          ]),
      listener: (context, state) async {
        if (state.status == LoginStatus.loginSuccess) {
          context.goNamed(AppRoutes.home);
        } else if (state.status == LoginStatus.error) {
          AppToast.show(
            context: context,
            type: AppToastType.error,
            title: AppStrings.errorOccurred,
            description: state.message ?? '',
          );
        }
      },
    );
  }

  Future<void> _loginPressed() async {
    var isSuccess = cubit.validateInput();
    if (isSuccess) await cubit.loginApi();
  }
}
