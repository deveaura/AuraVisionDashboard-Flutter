import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../shared/presentation/widgets/custom_material_button.dart';
import '../../data/models/campus_area_model.dart';
import '../cubit/campus_areas_cubit.dart';

class DeleteCampusAreaDialog extends StatelessWidget {
  static Future<void> show(
    BuildContext context, {
    required CampusAreaModel campusAreaModel,
  }) async {
    return await showDialog(
      context: context,
      builder:
          (_) => BlocProvider.value(
            value: BlocProvider.of<CampusAreasCubit>(context),
            child: DeleteCampusAreaDialog(campusArea: campusAreaModel),
          ),
    );
  }

  final CampusAreaModel campusArea;
  const DeleteCampusAreaDialog({super.key, required this.campusArea});

  @override
  Widget build(BuildContext context) {
    final cubit = BlocProvider.of<CampusAreasCubit>(context);
    return AlertDialog(
      title: Text(AppStrings.deleteCampusArea).tr(),
      content:
          Text('${AppStrings.deleteConfirmation} "${campusArea.name}"?').tr(),
      actions: [
        TextButton(
          onPressed: () => context.pop(),
          child: Text(AppStrings.cancel).tr(),
        ),
        BlocConsumer<CampusAreasCubit, CampusAreasState>(
          listener: (context, state) {
            if (state.status == CampusAreasStatus.deleted) {
              context.pop();
            }
          },
          builder: (context, state) {
            return CustomMaterialButton(
              onPressed:
                  () => cubit.deleteCampusArea(
                    context,
                    campusAreaId: campusArea.id,
                  ),
              label: AppStrings.delete,
              isLoading: state.status == CampusAreasStatus.submitting,
            );
          },
        ),
      ],
    );
  }
}
