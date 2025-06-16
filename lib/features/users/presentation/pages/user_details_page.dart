import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/constants/api_urls.dart';
import '../../../../core/constants/app_routes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_input_decoration.dart';
import '../../../../core/theme/app_styles.dart';
import '../../../../core/utilities/globals.dart';
import '../../../../shared/presentation/cubit/user/user_cubit.dart';
import '../../../../shared/presentation/widgets/app_toast.dart';
import '../../../../shared/presentation/widgets/custom_material_button.dart';
import '../../../../shared/presentation/widgets/custom_text_form_field.dart';
import '../../../../shared/presentation/widgets/loading_dialog.dart';
import '../../../../shared/presentation/widgets/network_image_preview.dart';
import '../../../campus_areas/data/models/campus_area_model.dart';
import '../../../token_management/presentation/cubit/token_management_cubit.dart';
import '../../data/enums/user_role_enum.dart';
import '../cubit/user_details/user_details_cubit.dart';
import '../cubit/users/users_cubit.dart';

class UserDetailsPage extends StatefulWidget {
  final int? userId;
  const UserDetailsPage({super.key, this.userId});

  @override
  State<UserDetailsPage> createState() => _UserDetailsPageState();
}

class _UserDetailsPageState extends State<UserDetailsPage> {
  late final UserDetailsCubit _cubit;
  late final UsersCubit _usersCubit;
  late bool isAdmin;

  final _formKey = GlobalKey<FormBuilderState>();
  Uint8List? _pickedImage;

  final _noFocusNode = FocusNode(
    canRequestFocus: false,
    skipTraversal: true,
    descendantsAreTraversable: false,
  );

  @override
  void initState() {
    super.initState();
    _cubit = BlocProvider.of<UserDetailsCubit>(context);
    _usersCubit = BlocProvider.of<UsersCubit>(context);

    final userCubit = BlocProvider.of<UserCubit>(context);
    isAdmin = userCubit.state.userModel!.roleId == UserRole.admin.id;
    _cubit.init(context, userId: widget.userId, fetchCurrentUser: isAdmin);
  }

  @override
  void dispose() {
    _noFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<TokenManagementCubit, TokenManagementState>(
      listener: (context, state) {
        if (state is Authenticated &&
            _cubit.state.status == UserDetailsStatus.errorLoading) {
          _cubit.init(context, userId: widget.userId);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(AppStrings.userDetails, style: AppStyles.f23w700).tr(),
          centerTitle: true,
          surfaceTintColor: Theme.of(context).colorScheme.surface,
          leading: BackButton(onPressed: () => context.goNamed(AppRoutes.home)),
          actions: [
            Visibility(
              visible:
                  (GoRouter.of(context).state.uri.queryParameters['profile'] ==
                          'true' &&
                      !isAdmin),
              child: IconButton(
                onPressed: () {
                  context.pushReplacementNamed(
                    AppRoutes.userDetails,
                    queryParameters: {
                      'mode':
                          (_cubit.state.mode == UserDetailsMode.viewing)
                              ? 'editing'
                              : 'viewing',
                      'user_id': '${_cubit.state.user!.id}',
                      'profile': 'true',
                    },
                  );
                },
                icon: Icon(
                  (_cubit.state.mode == UserDetailsMode.viewing)
                      ? Icons.edit
                      : Icons.visibility,
                ),
              ),
            ),
            20.horizontalSpace,
          ],
        ),
        body: SafeArea(
          child: BlocConsumer<UserDetailsCubit, UserDetailsState>(
            listener: (context, state) {
              if (state.status == UserDetailsStatus.submitted) {
                AppToast.show(
                  context: context,
                  type: AppToastType.success,
                  description: AppStrings.operationSuccessful,
                );
                if (state.mode == UserDetailsMode.editing) {
                  _usersCubit.applyUserUpdate(state.user!);
                } else if (state.mode == UserDetailsMode.adding) {
                  _usersCubit.applyUserAddition(state.user!);
                }
                context.goNamed(AppRoutes.home);
              } else if (state.status == UserDetailsStatus.errorSubmitting &&
                  state.errorMessage != null &&
                  state.errorMessage!.isNotEmpty) {
                AppToast.show(
                  context: context,
                  type: AppToastType.error,
                  title: AppStrings.errorOccurred,
                  description: state.errorMessage!,
                );
              }
            },
            builder: (context, state) {
              if (state.status == UserDetailsStatus.loading) {
                return const LoadingDialog();
              } else if (state.status == UserDetailsStatus.errorLoading) {
                return Center(
                  child:
                      Text(state.errorMessage ?? AppStrings.errorOccurred).tr(),
                );
              }
              return SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  vertical: 20.h,
                  horizontal: 200.w,
                ),
                child: FormBuilder(
                  key: _formKey,
                  enabled: state.mode != UserDetailsMode.viewing,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildFormFields(state),
                      SizedBox(height: 20.h),
                      _buildActionButtons(state),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildImageWidget(UserDetailsState state) {
    final imageUrl = state.user?.profile!.image.url;

    return Stack(
      alignment: AlignmentDirectional.bottomEnd,
      children: [
        Container(
          height: 100.r,
          width: 100.r,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerHigh,
            shape: BoxShape.circle,
          ),
          child:
              (_pickedImage != null)
                  ? Image.memory(
                    _pickedImage!,
                    fit: BoxFit.cover,
                    height: 100.r,
                    width: 100.r,
                  )
                  : (imageUrl != null && imageUrl.isNotEmpty)
                  ? NetworkImagePreview(
                    imageUrl: '${ApiUrls.baseApiUrl}$imageUrl',
                    fit: BoxFit.cover,
                    height: 100.r,
                    width: 100.r,
                  )
                  : Icon(Icons.person, size: 70.sp),
        ),
        if (state.mode == UserDetailsMode.adding ||
            state.mode == UserDetailsMode.editing)
          IconButton(
            onPressed: () async {
              final picker = ImagePicker();
              final pickedFile = await picker.pickImage(
                source: ImageSource.gallery,
              );
              if (pickedFile != null) {
                final bytes = await pickedFile.readAsBytes();
                setState(() => _pickedImage = bytes);
              }
            },
            style: ButtonStyle(
              visualDensity: VisualDensity.compact,
              padding: WidgetStatePropertyAll(EdgeInsets.zero),
              backgroundColor: WidgetStatePropertyAll(
                Theme.of(context).colorScheme.primary,
              ),
            ),
            icon: Icon(Icons.edit, size: 15.sp),
          ),
      ],
    );
  }

  Widget _buildFormFields(UserDetailsState state) {
    final isAdding = state.mode == UserDetailsMode.adding;
    final isEditing = state.mode == UserDetailsMode.editing;
    final isViewing = state.mode == UserDetailsMode.viewing;
    final user = state.user;

    final initialValues =
        user != null
            ? {
              AppStrings.firstName: user.profile!.firstName,
              AppStrings.lastName: user.profile!.lastName,
              AppStrings.username: user.username,
              AppStrings.campusArea: state.campusAreas.firstWhere(
                (e) => e.id == user.campusAreaId,
              ),
              AppStrings.phoneNumber: user.profile!.phoneNumber,
              AppStrings.address: user.profile!.address,
              AppStrings.jobTitle: user.profile!.jobTitle,
              AppStrings.role:
                  UserRole.values
                      .firstWhere((r) => r.id == user.roleId)
                      .displayName,
              AppStrings.createdAt: formatDate(user.createdAt),
              AppStrings.updatedAt: formatDate(user.updatedAt),
            }
            : {AppStrings.username: " "};

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildImageWidget(state),
        20.horizontalSpace,
        Expanded(
          child: Column(
            children: [
              25.verticalSpace,
              Row(
                children: [
                  Expanded(child: _buildFirstNameField(initialValues)),
                  10.horizontalSpace,
                  Expanded(child: _buildLastNameField(initialValues)),
                ],
              ),
              20.verticalSpace,
              Row(
                children: [
                  Expanded(child: _buildUsernameField(initialValues)),
                  10.horizontalSpace,
                  Expanded(child: _buildPhoneNumberField(initialValues)),
                ],
              ),
              20.verticalSpace,
              _buildAddressField(initialValues),
              20.verticalSpace,
              Row(
                children: [
                  if (isAdding)
                    Expanded(child: _buildRoleDropdown(state))
                  else if (isViewing)
                    Expanded(child: _buildRoleField(initialValues)),
                  if (!isEditing) 10.horizontalSpace,
                  if (isAdding || isEditing)
                    Expanded(
                      child: _buildCampusAreaDropdown(state, initialValues),
                    )
                  else
                    Expanded(child: _buildCampusAreaField(initialValues)),
                  10.horizontalSpace,
                  Expanded(child: _buildJobTitleField(initialValues)),
                ],
              ),
              if (isAdding) ...[
                20.verticalSpace,
                _buildPasswordField(),
                20.verticalSpace,
                _buildConfirmPasswordField(),
              ],
              if (isViewing) ...[
                20.verticalSpace,
                Row(
                  children: [
                    Expanded(child: _buildCreatedAtField(initialValues)),
                    10.horizontalSpace,
                    Expanded(child: _buildUpdatedAtField(initialValues)),
                  ],
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  CustomTextFormField _buildFirstNameField(
    Map<dynamic, dynamic> initialValues,
  ) {
    return CustomTextFormField(
      label: AppStrings.firstName,
      labelMode: LabelMode.labelText,
      validator: FormBuilderValidators.firstName(
        regex: RegExp(r'^([A-Z]\S*)(\s[A-Z]\S*)*$'),
      ),
      initialValue: initialValues[AppStrings.firstName],
    );
  }

  CustomTextFormField _buildLastNameField(Map<dynamic, dynamic> initialValues) {
    return CustomTextFormField(
      label: AppStrings.lastName,
      labelMode: LabelMode.labelText,
      validator: FormBuilderValidators.lastName(
        regex: RegExp(r'^([A-Z]\S*)(\s[A-Z]\S*)*$'),
      ),
      initialValue: initialValues[AppStrings.lastName],
    );
  }

  CustomTextFormField _buildUsernameField(Map<dynamic, dynamic> initialValues) {
    return CustomTextFormField(
      label: AppStrings.username,
      labelMode: LabelMode.labelText,
      readOnly: true,
      focusNode: _noFocusNode,
      validator: FormBuilderValidators.username(
        allowDots: true,
        allowDash: true,
        allowSpecialChar: true,
      ),
      initialValue: initialValues[AppStrings.username],
      suffixIcon: BlocBuilder<UserDetailsCubit, UserDetailsState>(
        builder: (context, state) {
          if (state.mode == UserDetailsMode.viewing) {
            return SizedBox();
          }
          return Padding(
            padding: EdgeInsets.all(5.sp),
            child: IconButton(
              onPressed: () => generateUsername(state),
              padding: EdgeInsets.zero,
              visualDensity: VisualDensity.compact,
              icon: Icon(
                Icons.refresh,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
          );
        },
      ),
    );
  }

  void generateUsername(UserDetailsState state) {
    _formKey.currentState!.save();
    final String currentRole;
    if (state.mode == UserDetailsMode.adding) {
      final userRole =
          _formKey.currentState!.value[AppStrings.role] as UserRole;

      currentRole = (userRole == UserRole.admin) ? "Admin" : "Security";
    } else {
      final userRole = UserRole.values.firstWhere(
        (e) => e.id == state.user!.roleId,
      );

      currentRole = (userRole == UserRole.admin) ? "Admin" : "Security";
    }

    final username = _cubit.generateUsername(currentRole);
    _formKey.currentState!.patchValue({AppStrings.username: username});
  }

  CustomTextFormField _buildPhoneNumberField(
    Map<dynamic, dynamic> initialValues,
  ) {
    return CustomTextFormField(
      label: AppStrings.phoneNumber,
      labelMode: LabelMode.labelText,
      validator: FormBuilderValidators.phoneNumber(regex: RegExp(r'^09\d{8}$')),
      initialValue: initialValues[AppStrings.phoneNumber],
    );
  }

  CustomTextFormField _buildAddressField(Map<dynamic, dynamic> initialValues) {
    return CustomTextFormField(
      label: AppStrings.address,
      labelMode: LabelMode.labelText,
      validator: FormBuilderValidators.required(),
      initialValue: initialValues[AppStrings.address],
    );
  }

  FormBuilderDropdown<UserRole> _buildRoleDropdown(UserDetailsState state) {
    return FormBuilderDropdown<UserRole>(
      name: AppStrings.role,
      initialValue: UserRole.security,
      isDense: false,
      decoration: AppInputDecoration(context).copyWith(
        labelText: AppStrings.role.tr(),
        contentPadding: EdgeInsets.symmetric(horizontal: 20.sp, vertical: 8.sp),
      ),
      dropdownColor: Theme.of(context).colorScheme.primaryContainer,
      borderRadius: BorderRadius.circular(16.r),
      items:
          UserRole.values
              .where((role) => role != UserRole.superAdmin)
              .map(
                (role) => DropdownMenuItem(
                  value: role,
                  child:
                      Text(
                        role.displayName,
                        style: AppStyles.f18w400.copyWith(
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                      ).tr(),
                ),
              )
              .toList(),
      validator: FormBuilderValidators.required(),
      onChanged: (value) => generateUsername(state),
    );
  }

  CustomTextFormField _buildRoleField(Map<dynamic, dynamic> initialValues) {
    return CustomTextFormField(
      label: AppStrings.role,
      labelMode: LabelMode.labelText,
      initialValue: initialValues[AppStrings.role],
      enabled: false,
    );
  }

  FormBuilderDropdown<CampusAreaModel> _buildCampusAreaDropdown(
    UserDetailsState state,
    Map<dynamic, dynamic> initialValues,
  ) {
    return FormBuilderDropdown<CampusAreaModel>(
      name: AppStrings.campusArea,
      isDense: false,
      decoration: AppInputDecoration(context).copyWith(
        labelText: AppStrings.campusArea.tr(),
        contentPadding: EdgeInsets.symmetric(horizontal: 20.sp, vertical: 8.sp),
      ),
      dropdownColor: Theme.of(context).colorScheme.primaryContainer,
      borderRadius: BorderRadius.circular(16.r),
      items:
          state.campusAreas
              .map(
                (campus) => DropdownMenuItem(
                  value: campus,
                  child: Text(
                    campus.name,
                    style: AppStyles.f18w400.copyWith(
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                ),
              )
              .toList(),
      validator: FormBuilderValidators.required(),
      initialValue: initialValues[AppStrings.campusArea],
    );
  }

  CustomTextFormField _buildCampusAreaField(
    Map<dynamic, dynamic> initialValues,
  ) {
    return CustomTextFormField(
      label: AppStrings.campusArea,
      labelMode: LabelMode.labelText,
      initialValue: initialValues[AppStrings.campusArea].name,
    );
  }

  CustomTextFormField _buildJobTitleField(Map<dynamic, dynamic> initialValues) {
    return CustomTextFormField(
      label: AppStrings.jobTitle,
      labelMode: LabelMode.labelText,
      validator: FormBuilderValidators.required(),
      initialValue: initialValues[AppStrings.jobTitle],
    );
  }

  CustomTextFormField _buildPasswordField() {
    return CustomTextFormField(
      label: AppStrings.password,
      labelMode: LabelMode.labelText,
      obscureText: true,
      validator: passwordValidator,
    );
  }

  CustomTextFormField _buildConfirmPasswordField() {
    return CustomTextFormField(
      label: AppStrings.confirmPassword,
      labelMode: LabelMode.labelText,
      obscureText: true,
      validator: (String? value) {
        final newPassword =
            _formKey.currentState?.value[AppStrings.password] ?? "";
        if (value != newPassword) {
          return AppStrings.passwordNotMatch;
        }
        return null; // all good
      },
    );
  }

  CustomTextFormField _buildCreatedAtField(
    Map<dynamic, dynamic> initialValues,
  ) {
    return CustomTextFormField(
      label: AppStrings.createdAt,
      labelMode: LabelMode.labelText,
      initialValue: initialValues[AppStrings.createdAt],
      enabled: false,
    );
  }

  CustomTextFormField _buildUpdatedAtField(
    Map<dynamic, dynamic> initialValues,
  ) {
    return CustomTextFormField(
      label: AppStrings.updatedAt,
      labelMode: LabelMode.labelText,
      initialValue: initialValues[AppStrings.updatedAt],
      enabled: false,
    );
  }

  Widget _buildActionButtons(UserDetailsState state) {
    final isAdding = state.mode == UserDetailsMode.adding;
    final isEditing = state.mode == UserDetailsMode.editing;
    final isViewing = state.mode == UserDetailsMode.viewing;

    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        if (isAdding || isEditing)
          _buildSubmitButton(isAdding, isEditing, state),
        SizedBox(width: 10.w),
        if (isEditing) _buildResetButton(),
        SizedBox(width: 10.w),
        _buildBackButton(isViewing),
      ],
    );
  }

  CustomMaterialButton _buildSubmitButton(
    bool isAdding,
    bool isEditing,
    UserDetailsState state,
  ) {
    return CustomMaterialButton(
      label: isAdding ? AppStrings.add : AppStrings.save,
      onPressed: () {
        if (_formKey.currentState?.saveAndValidate() ?? false) {
          final values = _formKey.currentState!.value;
          if (isAdding) {
            if (_pickedImage == null) {
              AppToast.show(
                context: context,
                type: AppToastType.error,
                description: AppStrings.pleasePickImage,
              );
              return;
            }
            _cubit.addUser(
              context,
              roleId: (values[AppStrings.role] as UserRole).id,
              campusAreaId:
                  (values[AppStrings.campusArea] as CampusAreaModel).id,
              username: values[AppStrings.username],
              password: values[AppStrings.password],
              passwordConfirmation: values[AppStrings.confirmPassword],
              firstName: values[AppStrings.firstName],
              lastName: values[AppStrings.lastName],
              phoneNumber: values[AppStrings.phoneNumber],
              address: values[AppStrings.address],
              jobTitle: values[AppStrings.jobTitle],
              image: _pickedImage!,
            );
          } else if (isEditing) {
            _cubit.updateUser(
              context,
              userId: state.user!.id,
              username: values[AppStrings.username],
              campusAreaId:
                  (values[AppStrings.campusArea] as CampusAreaModel).id,
              firstName: values[AppStrings.firstName],
              lastName: values[AppStrings.lastName],
              phoneNumber: values[AppStrings.phoneNumber],
              address: values[AppStrings.address],
              jobTitle: values[AppStrings.jobTitle],
            );
            if (_pickedImage != null) {
              _cubit.updateProfileImage(
                context,
                userId: state.user!.id,
                image: _pickedImage!,
              );
            }
          }
        }
      },
      isLoading: state.status == UserDetailsStatus.submitting,
    );
  }

  CustomMaterialButton _buildResetButton() {
    return CustomMaterialButton(
      label: AppStrings.reset,
      onPressed: () {
        _formKey.currentState?.reset();
        setState(() {
          _pickedImage = null;
        });
      },
    );
  }

  CustomMaterialButton _buildBackButton(bool isViewing) {
    return CustomMaterialButton(
      label: isViewing ? AppStrings.back : AppStrings.cancel,
      onPressed: () => context.goNamed(AppRoutes.home),
    );
  }
}
