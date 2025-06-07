// lib/features/campus_areas/presentation/pages/campus_areas_page.dart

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
import '../../../../shared/presentation/widgets/app_toast.dart';
import '../../../../shared/presentation/widgets/custom_material_button.dart';
import '../../../../shared/presentation/widgets/custom_text_form_field.dart';
import '../../../campus_areas/data/models/campus_area_model.dart';
import '../../../token_management/presentation/cubit/token_management_cubit.dart';
import '../cubit/campus_areas_cubit.dart';

part '../widgets/send_broadcast_dialog.dart';

class CampusAreasPage extends StatefulWidget {
  const CampusAreasPage({super.key});

  @override
  State<CampusAreasPage> createState() => _CampusAreasPageState();
}

class _CampusAreasPageState extends State<CampusAreasPage> {
  late final CampusAreasCubit _cubit;

  @override
  void initState() {
    super.initState();
    _cubit = context.read<CampusAreasCubit>();
    _cubit.init(context);
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<TokenManagementCubit, TokenManagementState>(
      listener: (context, state) {
        if (state is Authenticated &&
            _cubit.state.status == CampusAreasStatus.error) {
          _cubit.init(context);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Padding(
            padding: EdgeInsetsDirectional.only(start: 40.w),
            child: Text(AppStrings.campusAreas, style: AppStyles.f20w700).tr(),
          ),
          actionsPadding: EdgeInsets.symmetric(horizontal: 80.w),
          actions: [
            FilledButton.icon(
              onPressed: () => _showAddEditDialog(context),
              style: ButtonStyle(
                shape: WidgetStatePropertyAll(
                  RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                ),
              ),
              icon: Icon(Icons.add, size: 18.sp),
              label: Text(AppStrings.add, style: AppStyles.f18w400).tr(),
            ),
          ],
        ),
        body: SafeArea(
          child: BlocConsumer<CampusAreasCubit, CampusAreasState>(
            listenWhen:
                (_, current) => [
                  CampusAreasStatus.error,
                  CampusAreasStatus.added,
                  CampusAreasStatus.updated,
                  CampusAreasStatus.deleted,
                ].contains(current.status),
            listener: (context, state) {
              if (state.status == CampusAreasStatus.error &&
                  state.message != null &&
                  state.message!.isNotEmpty) {
                AppToast.show(
                  context: context,
                  type: AppToastType.error,
                  description: state.message!,
                );
                _cubit.clearMessage();
              } else if (state.status == CampusAreasStatus.added) {
                AppToast.show(
                  context: context,
                  type: AppToastType.success,
                  description: AppStrings.campusAreaAdded,
                );
              } else if (state.status == CampusAreasStatus.updated) {
                AppToast.show(
                  context: context,
                  type: AppToastType.success,
                  description: AppStrings.campusAreaUpdated,
                );
              } else if (state.status == CampusAreasStatus.deleted) {
                AppToast.show(
                  context: context,
                  type: AppToastType.success,
                  description: AppStrings.campusAreaDeleted,
                );
              }
            },
            builder: (context, state) {
              if (state.status == CampusAreasStatus.loading) {
                return const Center(child: CircularProgressIndicator());
              }
              if (state.campusAreas.isEmpty) {
                return Center(child: Text(AppStrings.noCampusAreasFound).tr());
              }

              return Align(
                alignment: Alignment.topCenter,
                child: SingleChildScrollView(
                  padding: EdgeInsets.all(20.w),
                  child: DataTable(
                    columns: [
                      DataColumn(label: Text(AppStrings.name).tr()),
                      DataColumn(label: Text(AppStrings.description).tr()),
                      DataColumn(label: Text(AppStrings.floors).tr()),
                      DataColumn(
                        label: Text(AppStrings.actions).tr(),
                        headingRowAlignment: MainAxisAlignment.center,
                      ),
                    ],
                    rows:
                        state.campusAreas.map((campusArea) {
                          return DataRow(
                            cells: [
                              DataCell(Text(campusArea.name)),
                              DataCell(Text(campusArea.description)),
                              DataCell(
                                Center(
                                  child: Text(campusArea.floors.toString()),
                                ),
                              ),
                              DataCell(
                                Row(
                                  children: [
                                    IconButton(
                                      tooltip: AppStrings.edit,
                                      icon: const Icon(Icons.edit),
                                      onPressed:
                                          () => _showAddEditDialog(
                                            context,
                                            campusArea: campusArea,
                                          ),
                                    ),
                                    IconButton(
                                      tooltip: AppStrings.delete,
                                      icon: const Icon(Icons.delete),
                                      onPressed:
                                          () => _showDeleteConfirmationDialog(
                                            context,
                                            campusArea,
                                          ),
                                    ),
                                    // Send notification button
                                    IconButton(
                                      icon: Icon(Icons.send_rounded),
                                      onPressed:
                                          () => _SendBroadcastDialog.show(
                                            context,
                                            campusArea: campusArea,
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

  Future<void> _showAddEditDialog(
    BuildContext context, {
    CampusAreaModel? campusArea,
  }) async {
    final isEditing = campusArea != null;
    final formKey = GlobalKey<FormBuilderState>();

    final nameController = TextEditingController(text: campusArea?.name ?? '');
    final descriptionController = TextEditingController(
      text: campusArea?.description ?? '',
    );
    final floorsController = TextEditingController(
      text: campusArea?.floors.toString() ?? '',
    );

    await showDialog(
      context: context,
      builder:
          (_) => BlocProvider.value(
            value: BlocProvider.of<CampusAreasCubit>(context),
            child: AlertDialog(
              title:
                  Text(
                    isEditing
                        ? AppStrings.editCampusArea
                        : AppStrings.addCampusArea,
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
                        controller: nameController,
                        validator: FormBuilderValidators.required(
                          errorText: AppStrings.errorEmpty.tr(),
                        ),
                      ),
                      SizedBox(height: 20.h),
                      CustomTextFormField(
                        name: 'description',
                        label: AppStrings.description,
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
                        controller: floorsController,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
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
                TextButton(
                  onPressed: () => context.pop(),
                  child: Text(AppStrings.cancel).tr(),
                ),
                BlocConsumer<CampusAreasCubit, CampusAreasState>(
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
                            final updatedCampusArea = campusArea.copyWith(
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
                ),
              ],
            ),
          ),
    );
  }

  Future<void> _showDeleteConfirmationDialog(
    BuildContext context,
    CampusAreaModel campusArea,
  ) async {
    await showDialog(
      context: context,
      builder:
          (_) => BlocProvider.value(
            value: BlocProvider.of<CampusAreasCubit>(context),
            child: AlertDialog(
              title: Text(AppStrings.deleteCampusArea).tr(),
              content:
                  Text(
                    '${AppStrings.deleteConfirmation} "${campusArea.name}"?',
                  ).tr(),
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
                          () => _cubit.deleteCampusArea(
                            context,
                            campusAreaId: campusArea.id,
                          ),
                      label: AppStrings.delete,
                      isLoading: state.status == CampusAreasStatus.submitting,
                    );
                  },
                ),
              ],
            ),
          ),
    );
  }
}
