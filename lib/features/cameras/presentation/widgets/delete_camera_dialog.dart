import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../shared/presentation/widgets/custom_material_button.dart';
import '../../data/models/camera_model.dart';
import '../cubit/cameras_cubit.dart';

class DeleteCameraDialog extends StatelessWidget {
  static Future<void> show(
    BuildContext context, {
    required CameraModel cameraModel,
  }) async {
    return await showDialog(
      context: context,
      builder:
          (_) => BlocProvider.value(
            value: BlocProvider.of<CamerasCubit>(context),
            child: DeleteCameraDialog(camera: cameraModel),
          ),
    );
  }

  final CameraModel camera;
  const DeleteCameraDialog({super.key, required this.camera});

  @override
  Widget build(BuildContext context) {
    final cubit = BlocProvider.of<CamerasCubit>(context);
    return AlertDialog(
      title: Text(AppStrings.deleteCamera).tr(),
      content: Text('${AppStrings.deleteConfirmation} "${camera.name}"?').tr(),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(AppStrings.cancel).tr(),
        ),
        BlocConsumer<CamerasCubit, CamerasState>(
          listener: (context, state) {
            if (state.status == CamerasStatus.deleted) context.pop();
          },
          builder: (context, state) {
            return CustomMaterialButton(
              label: AppStrings.delete,
              onPressed: () => cubit.deleteCamera(context, cameraId: camera.id),
              isLoading: state.status == CamerasStatus.submitting,
            );
          },
        ),
      ],
    );
  }
}
