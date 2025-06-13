import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_styles.dart';
import '../../../../shared/presentation/widgets/custom_material_button.dart';
import '../../../../shared/presentation/widgets/custom_text_form_field.dart';
import '../../data/models/campus_area_model.dart';
import '../cubit/campus_areas_cubit.dart';

class ManageCampusAreaDialog extends StatefulWidget {
  static Future<void> show(
    BuildContext context, {
    CampusAreaModel? campusAreaModel,
  }) async {
    return await showDialog(
      context: context,
      builder:
          (_) => BlocProvider.value(
            value: BlocProvider.of<CampusAreasCubit>(context),
            child: ManageCampusAreaDialog(campusArea: campusAreaModel),
          ),
    );
  }

  final CampusAreaModel? campusArea;
  const ManageCampusAreaDialog({super.key, this.campusArea});

  @override
  State<ManageCampusAreaDialog> createState() => _ManageCampusAreaDialogState();
}

class _ManageCampusAreaDialogState extends State<ManageCampusAreaDialog> {
  late final bool isEditing;
  late final CampusAreasCubit _cubit;
  late final TextEditingController nameController;
  late final TextEditingController descriptionController;
  late final TextEditingController floorsController;

  final formKey = GlobalKey<FormBuilderState>();

  @override
  void initState() {
    super.initState();
    isEditing = widget.campusArea != null;
    nameController = TextEditingController(text: widget.campusArea?.name ?? '');
    descriptionController = TextEditingController(
      text: widget.campusArea?.description ?? '',
    );
    floorsController = TextEditingController(
      text: widget.campusArea?.floors.toString() ?? '',
    );
    _cubit = BlocProvider.of<CampusAreasCubit>(context);
  }

  @override
  void dispose() {
    nameController.dispose();
    descriptionController.dispose();
    floorsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title:
          Text(
            isEditing ? AppStrings.editCampusArea : AppStrings.addCampusArea,
          ).tr(),
      content: SizedBox(
        width: 400.w,
        child: FormBuilder(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CustomTextFormField(
                name: 'name',
                label: AppStrings.name,
                labelMode: LabelMode.labelText,
                controller: nameController,
                validator: FormBuilderValidators.required(
                  errorText: AppStrings.errorEmpty.tr(),
                ),
              ),
              SizedBox(height: 20.h),
              CustomTextFormField(
                name: 'description',
                label: AppStrings.description,
                labelMode: LabelMode.labelText,
                controller: descriptionController,
                maxLines: 3,
                validator: FormBuilderValidators.required(
                  errorText: AppStrings.errorEmpty.tr(),
                ),
              ),
              SizedBox(height: 20.h),
              CustomTextFormField(
                name: 'floors',
                label: AppStrings.floors,
                labelMode: LabelMode.labelText,
                controller: floorsController,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                validator: FormBuilderValidators.compose([
                  FormBuilderValidators.required(
                    errorText: AppStrings.errorEmpty.tr(),
                  ),
                  FormBuilderValidators.integer(
                    errorText: AppStrings.invalidNumber.tr(),
                  ),
                  FormBuilderValidators.min(
                    1,
                    errorText: AppStrings.minFloorsError.tr(),
                  ),
                ]),
              ),
            ],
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

  TextButton _buildCancelButton(BuildContext context) {
    return TextButton(
      onPressed: () => context.pop(),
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
    return BlocConsumer<CampusAreasCubit, CampusAreasState>(
      listener: (context, state) {
        final success = [
          CampusAreasStatus.added,
          CampusAreasStatus.updated,
        ].contains(state.status);

        if (success) context.pop();
      },
      builder: (context, state) {
        return CustomMaterialButton(
          onPressed: () {
            if (formKey.currentState?.saveAndValidate() ?? false) {
              final name = nameController.text.trim();
              final description = descriptionController.text.trim();
              final floors = floorsController.text.trim();

              if (isEditing) {
                final updatedCampusArea = widget.campusArea!.copyWith(
                  name: name,
                  description: description,
                  floors: floors,
                );
                _cubit.updateCampusArea(
                  context,
                  updatedArea: updatedCampusArea,
                );
              } else {
                _cubit.addCampusArea(
                  context,
                  name: name,
                  description: description,
                  floors: floors,
                );
              }
            }
          },
          label: isEditing ? AppStrings.save : AppStrings.add,
          isLoading: state.status == CampusAreasStatus.submitting,
        );
      },
    );
  }
}
