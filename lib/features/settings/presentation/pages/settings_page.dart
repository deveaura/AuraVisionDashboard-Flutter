import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_locals.dart';
import '../../../../core/constants/app_routes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_styles.dart';
import '../../../../shared/presentation/cubit/theme/theme_cubit.dart';
import '../../../../shared/presentation/cubit/user/user_cubit.dart';
import '../../../../shared/presentation/widgets/app_toast.dart';
import '../../../../shared/presentation/widgets/custom_app_bar.dart';
import '../../../../shared/presentation/widgets/custom_material_button.dart';
import '../../../../shared/presentation/widgets/custom_text_form_field.dart';
import '../../../../shared/presentation/widgets/loading_dialog.dart';
import '../../../users/data/enums/user_role_enum.dart';
import '../../../users/data/models/user_model.dart';
import '../../../users/presentation/cubit/users/users_cubit.dart';
import '../cubit/settings_cubit.dart';

part '../widgets/custom_radio_list_tile.dart';

class SettingsPage extends StatefulWidget {
  static Future<void> show(BuildContext context) async {
    await showDialog(
      context: context,
      builder: (_) {
        return MultiBlocProvider(
          providers: [
            BlocProvider(create: (context) => SettingsCubit()),
            BlocProvider.value(value: BlocProvider.of<UserCubit>(context)),
            BlocProvider.value(value: BlocProvider.of<UsersCubit>(context)),
          ],
          child: SettingsPage(),
        );
      },
    );
  }

  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  late final SettingsCubit cubit;
  late final bool isAdmin;

  @override
  void initState() {
    super.initState();
    cubit = BlocProvider.of<SettingsCubit>(context);
    final userCubit = BlocProvider.of<UserCubit>(context);
    isAdmin = userCubit.state.userModel!.roleId == UserRole.admin.id;
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: SizedBox(
        width: MediaQuery.sizeOf(context).width * 0.5,
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 5.w),
              child: CustomAppBar(title: AppStrings.settings),
            ),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    //  Theme section
                    30.verticalSpace,
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20.sp),
                      child: _buildSectionHeader(
                        context,
                        title: AppStrings.theme.tr(),
                        icon: Icons.contrast,
                      ),
                    ),
                    20.verticalSpace,
                    _buildThemeRadioButtons(),
                    40.verticalSpace,
                    Divider(
                      color: Theme.of(
                        context,
                      ).colorScheme.outline.withValues(alpha: 0.5),
                      thickness: 1.sp,
                    ),

                    //  Language section
                    20.verticalSpace,
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20.sp),
                      child: _buildSectionHeader(
                        context,
                        title: AppStrings.appLanguage.tr(),
                        icon: Icons.language,
                      ),
                    ),
                    20.verticalSpace,
                    _buildLanguageRadioButtons(context),
                    40.verticalSpace,
                    Divider(
                      color: Theme.of(
                        context,
                      ).colorScheme.outline.withValues(alpha: 0.5),
                      thickness: 1.sp,
                    ),

                    //  Logout button section
                    if (!isAdmin) ...[
                      20.verticalSpace,
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 5.sp),
                        child: _buildChangePasswordButton(context),
                      ),
                      40.verticalSpace,
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(
    BuildContext context, {
    required String title,
    required IconData icon,
  }) {
    return Row(
      children: [
        Icon(icon, size: 30.sp, color: Theme.of(context).colorScheme.onSurface),
        SizedBox(width: 10.sp),
        Text(
          "$title :",
          style: AppStyles.f25w700.copyWith(
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
      ],
    );
  }

  Widget _buildThemeRadioButtons() {
    return BlocBuilder<ThemeCubit, ThemeState>(
      builder: (context, state) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _CustomRadioListTile<ThemeMode>(
              value: ThemeMode.light,
              groupValue: state.themeMode,
              title: AppStrings.lightTheme,
              onChanged:
                  (value) => context.read<ThemeCubit>().setThemeMode(false),
            ),
            _CustomRadioListTile<ThemeMode>(
              value: ThemeMode.dark,
              groupValue: state.themeMode,
              title: AppStrings.darkTheme,
              onChanged:
                  (value) => context.read<ThemeCubit>().setThemeMode(true),
            ),
          ],
        );
      },
    );
  }

  Widget _buildLanguageRadioButtons(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _CustomRadioListTile<Locale>(
          value: AppLocals.arabicLocal,
          groupValue: context.locale,
          title: AppStrings.arabic,
          onChanged:
              (value) async => await _changeLanguage(context, value: value!),
        ),
        _CustomRadioListTile<Locale>(
          value: AppLocals.englishLocal,
          groupValue: context.locale,
          title: AppStrings.english,
          onChanged:
              (value) async => await _changeLanguage(context, value: value!),
        ),
      ],
    );
  }

  Future<void> _changeLanguage(
    BuildContext context, {
    required Locale value,
  }) async {
    LoadingDialog.show(context, color: Theme.of(context).colorScheme.surface);
    await Future.delayed(const Duration(milliseconds: 500));
    if (context.mounted) {
      await context.setLocale(value);
    }
    if (context.mounted) {
      context.goNamed(AppRoutes.splashScreen);
    }
  }

  Widget _buildChangePasswordButton(BuildContext context) {
    return BlocListener<SettingsCubit, SettingsState>(
      listener: (context, state) async {
        if (state.status == SettingsStatus.passwordChanged) {
        } else if (state.status == SettingsStatus.error) {
          AppToast.show(
            context: context,
            type: AppToastType.error,
            description: AppStrings.somethingWentWrong.tr(),
          );
        }
      },
      child: BlocBuilder<UserCubit, UserState>(
        builder: (context, state) {
          return ListTile(
            onTap: () {
              _showChangePasswordDialog(context, state.userModel!);
            },
            leading: Padding(
              padding: EdgeInsets.only(top: 5.sp),
              child: Icon(
                Icons.lock_outline,
                size: 30.sp,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
            title: Row(
              children: [
                Text(
                  AppStrings.changePassword,
                  style: AppStyles.f25w700.copyWith(
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ).tr(),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _showChangePasswordDialog(
    BuildContext context,
    UserModel user,
  ) async {
    final formKey = GlobalKey<FormBuilderState>();
    final passwordController = TextEditingController();
    final confirmPasswordController = TextEditingController();
    await showDialog(
      context: context,
      builder: (dialogContext) {
        return MultiBlocProvider(
          providers: [
            BlocProvider.value(value: BlocProvider.of<UserCubit>(context)),
            BlocProvider.value(value: BlocProvider.of<UsersCubit>(context)),
          ],
          child: AlertDialog(
            title: Text(AppStrings.changePassword).tr(),
            content: SizedBox(
              width: 400.w,
              child: FormBuilder(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    30.verticalSpace,
                    CustomTextFormField(
                      name: 'password',
                      label: AppStrings.newPassword,
                      controller: passwordController,
                      obscureText: true,
                      validator: FormBuilderValidators.compose([
                        FormBuilderValidators.required(),
                        FormBuilderValidators.minLength(8),
                      ]),
                    ),
                    SizedBox(height: 16.h),
                    CustomTextFormField(
                      name: 'confirmPassword',
                      label: AppStrings.confirmPassword,
                      controller: confirmPasswordController,
                      obscureText: true,
                      validator: FormBuilderValidators.compose([
                        FormBuilderValidators.required(),
                        (value) {
                          if (value != passwordController.text) {
                            return AppStrings.passwordsDoNotMatch.tr();
                          }
                          return null;
                        },
                      ]),
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(AppStrings.cancel).tr(),
              ),
              BlocConsumer<UsersCubit, UsersState>(
                listener: (context, state) {
                  if (state.status == UsersStatus.passwordChanged) {
                    Navigator.pop(context);
                  }
                },
                builder: (context, state) {
                  return CustomMaterialButton(
                    label: AppStrings.save,
                    onPressed: () {
                      if (formKey.currentState?.saveAndValidate() ?? false) {
                        cubit.resetUserPassword(
                          context,
                          userId: user.id,
                          password: passwordController.text,
                          passwordConfirmation: confirmPasswordController.text,
                        );
                      }
                    },
                    isLoading: state.status == UsersStatus.changingPassword,
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
