import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:form_builder_validators/form_builder_validators.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_styles.dart';
import '../../../../shared/presentation/widgets/app_toast.dart';
import '../../../../shared/presentation/widgets/custom_material_button.dart';
import '../../../../shared/presentation/widgets/custom_text_form_field.dart';
import '../../../campus_areas/data/models/campus_area_model.dart';
import '../../../token_management/presentation/cubit/token_management_cubit.dart';
import '../cubit/campus_areas_cubit.dart';
import '../widgets/delete_campus_dialog.dart';
import '../widgets/manage_campus_area_dialog.dart';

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
              onPressed: () => ManageCampusAreaDialog.show(context),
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
                                          () => ManageCampusAreaDialog.show(
                                            context,
                                            campusAreaModel: campusArea,
                                          ),
                                    ),
                                    IconButton(
                                      tooltip: AppStrings.delete,
                                      icon: Icon(Icons.delete),
                                      onPressed:
                                          () => DeleteCampusAreaDialog.show(
                                            context,
                                            campusAreaModel: campusArea,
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
}
