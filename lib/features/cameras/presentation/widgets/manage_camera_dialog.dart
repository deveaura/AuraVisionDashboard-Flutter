import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_styles.dart';
import '../../../../shared/presentation/widgets/app_toast.dart';
import '../../../../shared/presentation/widgets/custom_material_button.dart';
import '../../../../shared/presentation/widgets/custom_text_form_field.dart';
import '../../data/models/camera_model.dart';
import '../cubit/cameras_cubit.dart';

class ManageCameraDialog extends StatefulWidget {
  static Future<void> show(
    BuildContext context, {
    CameraModel? cameraModel,
  }) async {
    return await showDialog(
      context: context,
      barrierDismissible: false,
      builder:
          (_) => BlocProvider.value(
            value: BlocProvider.of<CamerasCubit>(context),
            child: ManageCameraDialog(camera: cameraModel),
          ),
    );
  }

  final CameraModel? camera;
  const ManageCameraDialog({super.key, this.camera});

  @override
  State<ManageCameraDialog> createState() => _ManageCameraDialogState();
}

class _ManageCameraDialogState extends State<ManageCameraDialog> {
  late final bool isEditing;
  late final CamerasCubit _cubit;
  late final TextEditingController ipController,
      portController,
      floorController,
      descriptionController;

  final formKey = GlobalKey<FormBuilderState>();
  Uint8List? pickedImage;

  @override
  void initState() {
    super.initState();
    isEditing = widget.camera != null;
    ipController = TextEditingController(text: widget.camera?.ip ?? '');
    portController = TextEditingController(text: widget.camera?.port ?? '');
    floorController = TextEditingController(text: widget.camera?.floor ?? '');
    descriptionController = TextEditingController(
      text: widget.camera?.description ?? '',
    );
    _cubit = BlocProvider.of<CamerasCubit>(context);
  }

  @override
  void dispose() {
    ipController.dispose();
    portController.dispose();
    floorController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title:
          Text(isEditing ? AppStrings.editCamera : AppStrings.addCamera).tr(),
      content: StatefulBuilder(
        builder:
            (context, setState) => SizedBox(
              width: 400.w,
              child: SingleChildScrollView(
                child: FormBuilder(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _buildIPField(),
                      16.verticalSpace,
                      _buildPortField(),
                      16.verticalSpace,
                      _buildFloorField(),
                      16.verticalSpace,
                      _buildDescriptionField(),
                      16.verticalSpace,
                      _buildPickImageButton(setState),
                      if (pickedImage != null)
                        SizedBox(
                          height: 150.h,
                          child: Image.memory(
                            pickedImage!,
                            fit: BoxFit.contain,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
      ),
      actions: [
        _buildCancelButton(context),
        5.horizontalSpace,
        _buildSubmitButton(),
      ],
    );
  }

  CustomTextFormField _buildIPField() {
    return CustomTextFormField(
      name: 'ip',
      label: AppStrings.ipAddress,
      labelMode: LabelMode.labelText,
      controller: ipController,
      validator: FormBuilderValidators.ip(),
      keyboardType: TextInputType.number,
    );
  }

  CustomTextFormField _buildPortField() {
    return CustomTextFormField(
      name: 'port',
      label: AppStrings.port,
      labelMode: LabelMode.labelText,
      controller: portController,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      validator: FormBuilderValidators.portNumber(),
      keyboardType: TextInputType.number,
    );
  }

  CustomTextFormField _buildFloorField() {
    return CustomTextFormField(
      name: 'floor',
      label: AppStrings.floor,
      labelMode: LabelMode.labelText,
      controller: floorController,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      validator: FormBuilderValidators.required(
        errorText: AppStrings.errorEmpty.tr(),
      ),
    );
  }

  CustomTextFormField _buildDescriptionField() {
    return CustomTextFormField(
      name: 'description',
      label: AppStrings.description,
      labelMode: LabelMode.labelText,
      controller: descriptionController,
      maxLines: 3,
      validator: FormBuilderValidators.required(
        errorText: AppStrings.errorEmpty.tr(),
      ),
    );
  }

  TextButton _buildPickImageButton(StateSetter setState) {
    return TextButton.icon(
      icon: const Icon(Icons.image),
      label:
          Text(
            pickedImage == null ? AppStrings.pickImage : AppStrings.changeImage,
          ).tr(),
      onPressed: () async {
        final image = await ImagePicker().pickImage(
          source: ImageSource.gallery,
        );
        if (image != null) {
          pickedImage = await image.readAsBytes();
          setState(() {});
        }
      },
    );
  }

  TextButton _buildCancelButton(BuildContext context) {
    return TextButton(
      onPressed: () => Navigator.pop(context),
      child:
          Text(
            AppStrings.cancel,
            style: AppStyles.f18w400.copyWith(
              color: Theme.of(context).colorScheme.primary,
            ),
          ).tr(),
    );
  }

  Widget _buildSubmitButton() {
    return BlocConsumer<CamerasCubit, CamerasState>(
      listener: (context, state) {
        final success = [
          CamerasStatus.added,
          CamerasStatus.updated,
        ].contains(state.status);

        if (success) context.pop();
      },
      builder: (context, state) {
        return CustomMaterialButton(
          label: isEditing ? AppStrings.save : AppStrings.add,
          isLoading: state.status == CamerasStatus.submitting,
          onPressed: () {
            if (formKey.currentState?.saveAndValidate() ?? false) {
              final ip = ipController.text.trim();
              final port = portController.text.trim();
              final floor = floorController.text.trim();
              final description = descriptionController.text.trim();
              if (isEditing) {
                final updated = widget.camera?.copyWith(
                  ip: ip,
                  port: port,
                  floor: floor,
                  description: description,
                );
                _cubit.updateCamera(context, camera: updated!);
                if (pickedImage != null) {
                  _cubit.updateCameraImage(
                    context,
                    camera: widget.camera!,
                    image: pickedImage!,
                  );
                }
              } else {
                if (pickedImage == null) {
                  AppToast.show(
                    context: context,
                    type: AppToastType.error,
                    title: AppStrings.errorOccurred,
                    description: AppStrings.pleasePickImage,
                  );
                  return;
                }
                _cubit.addCamera(
                  context,
                  campusAreaId: _cubit.state.selectedCampusArea!.id,
                  ip: ip,
                  port: port,
                  floor: floor,
                  description: description,
                  image: pickedImage!,
                );
              }
            }
          },
        );
      },
    );
  }
}
