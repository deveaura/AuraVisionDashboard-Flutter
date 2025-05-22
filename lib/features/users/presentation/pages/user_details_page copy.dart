import 'dart:typed_data';

import 'package:easy_localization/easy_localization.dart';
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
import '../../../../core/utilities/globals.dart';
import '../../../../shared/presentation/widgets/app_toast.dart';
import '../../../../shared/presentation/widgets/custom_material_button.dart';
import '../../../../shared/presentation/widgets/custom_text_form_field.dart';
import '../../../../shared/presentation/widgets/loading_dialog.dart';
import '../../../../shared/presentation/widgets/network_image_preview.dart';
import '../../../campus_areas/data/models/campus_area_model.dart';
import '../../data/enums/user_role_enum.dart';
import '../cubit/user_details/user_details_cubit.dart';

class UserDetailsPage extends StatefulWidget {
  const UserDetailsPage({super.key});

  @override
  State<UserDetailsPage> createState() => _UserDetailsPageState();
}

class _UserDetailsPageState extends State<UserDetailsPage> {
  late final UserDetailsCubit _cubit;
  final _formKey = GlobalKey<FormBuilderState>();
  Uint8List? _pickedImage;

  @override
  void initState() {
    super.initState();
    _cubit = BlocProvider.of<UserDetailsCubit>(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppStrings.userDetails).tr(),
        leading: BackButton(onPressed: () => context.goNamed(AppRoutes.home)),
        surfaceTintColor: Theme.of(context).colorScheme.surface,
      ),
      body: SafeArea(
        child: BlocConsumer<UserDetailsCubit, UserDetailsState>(
          listener: (context, state) {
            if (state.status == UserDetailsStatus.success) {
              AppToast.show(
                context: context,
                type: AppToastType.success,
                description: AppStrings.operationSuccessful,
              );
            } else if (state.status == UserDetailsStatus.error) {
              AppToast.show(
                context: context,
                type: AppToastType.error,
                title: AppStrings.errorOccurred,
                description: state.errorMessage ?? '',
              );
            }
          },
          buildWhen: (previous, current) => previous.mode == current.mode,
          builder: (context, state) {
            if (state.status == UserDetailsStatus.loading) {
              return const LoadingDialog();
            }
            if (state.status == UserDetailsStatus.error) {
              return Center(
                child:
                    Text(state.errorMessage ?? AppStrings.errorOccurred).tr(),
              );
            }
            return SingleChildScrollView(
              padding: EdgeInsets.all(20.w),
              child: FormBuilder(
                key: _formKey,
                enabled: state.mode == UserDetailsMode.editing,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildImageWidget(state),
                    SizedBox(height: 20.h),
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
    );
  }

  Widget _buildImageWidget(UserDetailsState state) {
    final imageUrl = state.user?.profile.image.url;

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
        if (state.mode == UserDetailsMode.editing)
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
    final user = state.user!;
    return Column(
      children: [
        CustomTextFormField(
          name: 'firstName',
          label: AppStrings.firstName,
          labelMode: LabelMode.labelText,
          initialValue: user.profile.firstName,
          validator: FormBuilderValidators.required(),
        ),
        SizedBox(height: 16.h),
        CustomTextFormField(
          name: 'lastName',
          label: AppStrings.lastName,
          labelMode: LabelMode.labelText,
          initialValue: user.profile.lastName,
          validator: FormBuilderValidators.required(),
        ),
        SizedBox(height: 16.h),
        CustomTextFormField(
          name: 'username',
          label: AppStrings.username,
          labelMode: LabelMode.labelText,
          initialValue: user.username,
          validator: FormBuilderValidators.required(),
        ),
        SizedBox(height: 16.h),
        CustomTextFormField(
          name: 'role',
          label: AppStrings.role,
          labelMode: LabelMode.labelText,
          initialValue:
              UserRole.values.firstWhere((r) => r.id == user.roleId).name,
          enabled: false,
        ),
        SizedBox(height: 16.h),
        FormBuilderDropdown<CampusAreaModel>(
          name: 'campusArea',
          decoration: AppInputDecoration(
            context,
          ).copyWith(labelText: AppStrings.campusArea.tr()),
          items:
              state.campusAreas
                  .map(
                    (campus) => DropdownMenuItem(
                      value: campus,
                      child: Text(campus.name),
                    ),
                  )
                  .toList(),
          initialValue: state.campusAreas.firstWhere(
            (e) => e.id == user.campusAreaId,
          ),
          validator: FormBuilderValidators.required(),
        ),
        SizedBox(height: 16.h),
        CustomTextFormField(
          name: 'phoneNumber',
          label: AppStrings.phoneNumber,
          labelMode: LabelMode.labelText,
          initialValue: user.profile.phoneNumber,
          validator: FormBuilderValidators.required(),
        ),
        SizedBox(height: 16.h),
        CustomTextFormField(
          name: 'address',
          label: AppStrings.address,
          labelMode: LabelMode.labelText,
          initialValue: user.profile.address,
          validator: FormBuilderValidators.required(),
        ),
        SizedBox(height: 16.h),
        CustomTextFormField(
          name: 'jobTitle',
          label: AppStrings.jobTitle,
          labelMode: LabelMode.labelText,
          initialValue: user.profile.jobTitle,
          validator: FormBuilderValidators.required(),
        ),
        SizedBox(height: 16.h),
        CustomTextFormField(
          name: 'createdAt',
          label: AppStrings.createdAt,
          labelMode: LabelMode.labelText,
          initialValue: formatDate(user.createdAt),
          enabled: false,
        ),
        SizedBox(height: 16.h),
        CustomTextFormField(
          name: 'updatedAt',
          label: AppStrings.updatedAt,
          labelMode: LabelMode.labelText,
          initialValue: formatDate(user.updatedAt),
          enabled: false,
        ),
      ],
    );
  }

  Widget _buildActionButtons(UserDetailsState state) {
    final isEditing = state.mode == UserDetailsMode.editing;
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        if (isEditing)
          CustomMaterialButton(
            label: AppStrings.save,
            onPressed: () {
              if (_formKey.currentState?.saveAndValidate() ?? false) {
                final values = _formKey.currentState!.value;
                _cubit.updateUser(
                  userId: state.user!.id,
                  username: values['username'],
                  campusAreaId: (values['campusArea'] as CampusAreaModel).id,
                  firstName: values['firstName'],
                  lastName: values['lastName'],
                  phoneNumber: values['phoneNumber'],
                  address: values['address'],
                  jobTitle: values['jobTitle'],
                );
                if (_pickedImage != null) {
                  _cubit.updateProfileImage(
                    userId: state.user!.id,
                    image: _pickedImage!,
                  );
                }
              }
            },
            isLoading: state.status == UserDetailsStatus.submitting,
          ),
        SizedBox(width: 10.w),
        if (isEditing)
          CustomMaterialButton(
            label: AppStrings.reset,
            onPressed: () {
              _formKey.currentState?.reset();
              setState(() {
                _pickedImage = null;
              });
            },
          ),
        SizedBox(width: 10.w),
        CustomMaterialButton(
          label: AppStrings.back,
          onPressed: () => context.goNamed(AppRoutes.home),
        ),
      ],
    );
  }
}
