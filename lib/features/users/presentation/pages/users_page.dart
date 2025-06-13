import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/api_urls.dart';
import '../../../../core/constants/app_routes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_styles.dart';
import '../../../../shared/presentation/widgets/app_toast.dart';
import '../../../../shared/presentation/widgets/custom_material_button.dart';
import '../../../../shared/presentation/widgets/custom_text_form_field.dart';
import '../../../../shared/presentation/widgets/loading_dialog.dart';
import '../../../../shared/presentation/widgets/network_image_preview.dart';
import '../../../campus_areas/data/models/campus_area_model.dart';
import '../../../token_management/presentation/cubit/token_management_cubit.dart';
import '../../data/enums/user_role_enum.dart';
import '../../data/models/user_model.dart';
import '../cubit/users/users_cubit.dart';

part '../widgets/send_notification_dialog.dart';

class UsersPage extends StatefulWidget {
  const UsersPage({super.key});

  @override
  State<UsersPage> createState() => _UsersPageState();
}

class _UsersPageState extends State<UsersPage> {
  late final UsersCubit _cubit;
  final _scrollController = ScrollController();
  final _searchController = TextEditingController();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _cubit = BlocProvider.of<UsersCubit>(context);
    _scrollController.addListener(_onScroll);
    _cubit.init(context);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
            _scrollController.position.maxScrollExtent - 200 &&
        _cubit.state.status != UsersStatus.loadingMore &&
        _cubit.state.usersModel?.nextPageUrl != null) {
      _cubit.fetchNextPage(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<TokenManagementCubit, TokenManagementState>(
      listener: (context, state) {
        if (state is Authenticated &&
            (_cubit.state.status == UsersStatus.error ||
                _cubit.state.campusAreasStatus == CampusAreasStatus.error)) {
          _cubit.init(context);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Padding(
            padding: EdgeInsetsDirectional.only(start: 40.w),
            child: Text(AppStrings.users, style: AppStyles.f20w700).tr(),
          ),
          surfaceTintColor: Theme.of(context).colorScheme.surface,
          actionsPadding: EdgeInsets.symmetric(horizontal: 80.w),
          actions: [
            _buildCampusAreaDropdown(),
            10.horizontalSpace,
            _buildRoleDropdown(),
            10.horizontalSpace,
            SizedBox(
              width: 250.w,
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  contentPadding: EdgeInsets.symmetric(
                    vertical: 15.sp,
                    horizontal: 10.sp,
                  ),
                  hintText: AppStrings.search.tr(),
                  prefixIcon: Icon(Icons.search),
                  isDense: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.r),
                    borderSide: BorderSide.none,
                  ),
                  filled: true,
                  fillColor: Theme.of(context).colorScheme.surfaceContainerHigh,
                ),
                onChanged: (value) {
                  if (_debounce?.isActive ?? false) _debounce!.cancel();
                  _debounce = Timer(const Duration(milliseconds: 750), () {
                    _cubit.updateSearchQuery(context, query: value.trim());
                  });
                },
              ),
            ),
            10.horizontalSpace,
            FilledButton.icon(
              onPressed:
                  () => context.goNamed(
                    AppRoutes.userDetails,
                    queryParameters: {'mode': 'adding'},
                  ),
              style: ButtonStyle(
                padding: WidgetStatePropertyAll(EdgeInsets.all(15.sp)),
                shape: WidgetStatePropertyAll(
                  RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                ),
              ),
              icon: Icon(Icons.add, size: 18.sp),
              label: Text(AppStrings.addUser, style: AppStyles.f18w400).tr(),
            ),
          ],
        ),
        body: SafeArea(
          child: BlocConsumer<UsersCubit, UsersState>(
            listenWhen:
                (_, current) => [
                  UsersStatus.error,
                  UsersStatus.passwordChanged,
                  UsersStatus.statusChanged,
                ].contains(current.status),
            listener: (context, state) {
              if (state.status == UsersStatus.error &&
                  state.message != null &&
                  state.message!.isNotEmpty) {
                AppToast.show(
                  context: context,
                  type: AppToastType.error,
                  description: state.message!,
                );
              } else if (state.status == UsersStatus.passwordChanged) {
                AppToast.show(
                  context: context,
                  type: AppToastType.success,
                  description: AppStrings.passwordChangedSuccess,
                );
              } else if (state.status == UsersStatus.statusChanged) {
                AppToast.show(
                  context: context,
                  type: AppToastType.success,
                  description: AppStrings.userStatusUpdated,
                );
              }
            },
            builder: (context, state) {
              if (state.status == UsersStatus.loading ||
                  state.campusAreasStatus == CampusAreasStatus.loading) {
                return LoadingDialog();
              }
              if (state.usersModel?.userModels.isEmpty ?? true) {
                return Center(
                  child:
                      Text(
                        AppStrings.noUsersFound,
                        style: AppStyles.f20w400,
                      ).tr(),
                );
              }
              return Align(
                alignment: Alignment.topCenter,
                child: SingleChildScrollView(
                  controller: _scrollController,
                  padding: EdgeInsets.all(20.w),
                  child: DataTable(
                    columns: [
                      DataColumn(label: Text(AppStrings.image).tr()),
                      DataColumn(label: Text(AppStrings.username).tr()),
                      DataColumn(label: Text(AppStrings.fullName).tr()),
                      DataColumn(label: Text(AppStrings.role).tr()),
                      DataColumn(label: Text(AppStrings.campusArea).tr()),
                      DataColumn(label: Text(AppStrings.phoneNumber).tr()),
                      DataColumn(label: Text(AppStrings.status).tr()),
                      DataColumn(
                        label: Text(AppStrings.actions).tr(),
                        headingRowAlignment: MainAxisAlignment.center,
                      ),
                    ],
                    rows:
                        state.usersModel!.userModels.map((user) {
                          return DataRow(
                            cells: [
                              DataCell(
                                Container(
                                  clipBehavior: Clip.antiAlias,
                                  margin: EdgeInsets.all(2.r),
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                  ),
                                  child: NetworkImagePreview(
                                    imageUrl:
                                        '${ApiUrls.baseApiUrl}${user.profile!.image.url}',
                                    width: 50.r,
                                    height: 50.r,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                              DataCell(Text(user.username)),
                              DataCell(
                                Text(
                                  '${user.profile!.firstName} ${user.profile!.lastName}',
                                ),
                              ),
                              DataCell(
                                Text(
                                  UserRole.values
                                      .firstWhere((r) => r.id == user.roleId)
                                      .displayName,
                                ),
                              ),
                              DataCell(Text(user.campusArea!.name)),
                              DataCell(Text(user.profile!.phoneNumber)),
                              DataCell(
                                Text(
                                  (user.status)
                                      ? AppStrings.enabled
                                      : AppStrings.disabled,
                                ),
                              ),
                              DataCell(
                                Row(
                                  children: [
                                    // View details button
                                    IconButton(
                                      icon: Icon(Icons.visibility),
                                      onPressed:
                                          () => context.goNamed(
                                            AppRoutes.userDetails,
                                            queryParameters: {
                                              'mode': 'viewing',
                                              'user_id': '${user.id}',
                                            },
                                          ),
                                      tooltip: AppStrings.viewDetails,
                                    ),
                                    // Edit button
                                    IconButton(
                                      icon: Icon(Icons.edit),
                                      onPressed:
                                          () => context.goNamed(
                                            AppRoutes.userDetails,
                                            queryParameters: {
                                              'mode': 'editing',
                                              'user_id': '${user.id}',
                                            },
                                          ),
                                      tooltip: AppStrings.edit,
                                    ),
                                    // Password button
                                    IconButton(
                                      icon: Icon(Icons.lock),
                                      onPressed:
                                          () => _showChangePasswordDialog(
                                            context,
                                            user,
                                          ),
                                      tooltip: AppStrings.changePassword,
                                    ),
                                    // Status button
                                    IconButton(
                                      icon: Icon(
                                        (user.status)
                                            ? Icons.block
                                            : Icons.check_circle,
                                      ),
                                      onPressed:
                                          () => _showStatusChangeDialog(
                                            context,
                                            user,
                                          ),
                                      tooltip:
                                          (user.status)
                                              ? AppStrings.disable
                                              : AppStrings.enable,
                                    ),
                                    // Send notification button
                                    IconButton(
                                      icon: Icon(Icons.send_rounded),
                                      onPressed:
                                          () => _SendNotificationDialog.show(
                                            context,
                                            user: user,
                                            cubit: _cubit,
                                          ),
                                      tooltip: AppStrings.sendNotification,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          );
                        }).toList(),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildCampusAreaDropdown() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: BlocBuilder<UsersCubit, UsersState>(
        buildWhen:
            (previous, current) =>
                previous.campusAreas != current.campusAreas ||
                previous.selectedCampusArea != current.selectedCampusArea,
        builder: (context, state) {
          return DropdownButton<CampusAreaModel?>(
            value: state.selectedCampusArea,
            items: [
              DropdownMenuItem(
                value: null,
                child: Text(AppStrings.allCampusAreas).tr(),
              ),
              ...state.campusAreas.map(
                (campus) =>
                    DropdownMenuItem(value: campus, child: Text(campus.name)),
              ),
            ],
            onChanged: (campusArea) {
              _cubit.changeSelectedCampusArea(context, campusArea: campusArea);
            },
            dropdownColor: Theme.of(context).colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(16.r),
          );
        },
      ),
    );
  }

  Widget _buildRoleDropdown() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: BlocBuilder<UsersCubit, UsersState>(
        buildWhen:
            (previous, current) =>
                previous.selectedRole != current.selectedRole,
        builder: (context, state) {
          return DropdownButton<UserRole?>(
            value: state.selectedRole,
            items: [
              DropdownMenuItem(
                value: null,
                child: Text(AppStrings.allRoles).tr(),
              ),
              ...UserRole.values
                  .where((role) => role != UserRole.superAdmin)
                  .map(
                    (role) => DropdownMenuItem(
                      value: role,
                      child: Text(role.displayName).tr(),
                    ),
                  ),
            ],
            onChanged: (role) {
              _cubit.changeSelectedRole(context, role: role);
            },
            dropdownColor: Theme.of(context).colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(16.r),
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
      builder: (context) {
        return BlocProvider.value(
          value: _cubit,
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
                    Text(
                      '${AppStrings.changePasswordFor} "${user.username}"',
                      style: AppStyles.f14w400,
                    ),
                    30.verticalSpace,
                    CustomTextFormField(
                      name: 'password',
                      label: AppStrings.newPassword,
                      labelMode: LabelMode.labelText,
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
                      labelMode: LabelMode.labelText,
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
                child:
                    Text(
                      AppStrings.cancel,
                      style: AppStyles.f18w400.copyWith(
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ).tr(),
              ),
              5.horizontalSpace,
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
                        _cubit.resetUserPassword(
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

  Future<void> _showStatusChangeDialog(
    BuildContext context,
    UserModel user,
  ) async {
    await showDialog(
      context: context,
      builder: (context) {
        return BlocProvider.value(
          value: _cubit,
          child: AlertDialog(
            title:
                Text(
                  (user.status)
                      ? AppStrings.disableUser
                      : AppStrings.enableUser,
                ).tr(),
            content:
                Text(
                  '${(user.status) ? AppStrings.disableConfirmation : AppStrings.enableConfirmation} "${user.username}"?',
                ).tr(),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child:
                    Text(
                      AppStrings.cancel,
                      style: AppStyles.f18w400.copyWith(
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ).tr(),
              ),
              5.horizontalSpace,
              BlocConsumer<UsersCubit, UsersState>(
                listener: (context, state) {
                  if (state.status == UsersStatus.statusChanged) {
                    Navigator.pop(context);
                  }
                },
                builder: (context, state) {
                  return CustomMaterialButton(
                    label: user.status ? AppStrings.disable : AppStrings.enable,
                    onPressed:
                        () => _cubit.updateUserStatus(
                          context,
                          userId: user.id,
                          isActive: !user.status,
                        ),
                    isLoading: state.status == UsersStatus.changingStatus,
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
