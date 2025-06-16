import 'dart:async';
import 'dart:js_interop';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:syncfusion_flutter_xlsio/xlsio.dart' as xlsio;
import 'package:web/web.dart' as web;

import '../../../../../../core/constants/app_strings.dart';
import '../../../../../../core/theme/app_styles.dart';
import '../../../../../../shared/presentation/widgets/app_toast.dart';
import '../../../../../../shared/presentation/widgets/loading_dialog.dart';
import '../../../../core/constants/app_routes.dart';
import '../../../../core/utilities/globals.dart';
import '../../../campus_areas/data/models/campus_area_model.dart';
import '../../../token_management/token_management.dart';
import '../../data/enums/time_filter_types_enum.dart';
import '../../data/enums/violation_status_enum.dart';
import '../../data/enums/violation_types_enum.dart';
import '../cubit/violations/violations_cubit.dart';

class ViolationsPage extends StatefulWidget {
  const ViolationsPage({super.key});

  @override
  State<ViolationsPage> createState() => _ViolationsPageState();
}

class _ViolationsPageState extends State<ViolationsPage> {
  late final ViolationsCubit _cubit;
  final _scrollController = ScrollController();
  final _searchController = TextEditingController();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _cubit = BlocProvider.of<ViolationsCubit>(context);
    _cubit.init(context);
    _scrollController.addListener(_onScroll);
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
        _cubit.state.violationsStatus != ViolationsStatus.loadingMore &&
        _cubit.state.violationsModel?.nextPageUrl != null) {
      _cubit.fetchNextPage(context);
    }
  }

  void _onSearchChanged(String value) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 750), () {
      _cubit.updateSearchQuery(context, query: value.trim());
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<TokenManagementCubit, TokenManagementState>(
      listener: (context, state) {
        if (state is Authenticated &&
            (_cubit.state.violationsStatus == ViolationsStatus.error ||
                _cubit.state.campusAreasStatus == CampusAreasStatus.error)) {
          _cubit.init(context);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Padding(
            padding: EdgeInsetsDirectional.only(start: 40.w),
            child: Text(AppStrings.violations, style: AppStyles.f20w700).tr(),
          ),
          surfaceTintColor: Theme.of(context).colorScheme.surface,
          actionsPadding: EdgeInsetsDirectional.only(end: 30.w),
          actions: _buildActions(),
        ),
        body: SafeArea(
          child: BlocConsumer<ViolationsCubit, ViolationsState>(
            listener: (context, state) {
              if (state.violationsStatus == ViolationsStatus.error &&
                  state.violationsMessage != null &&
                  state.violationsMessage!.isNotEmpty) {
                AppToast.show(
                  context: context,
                  type: AppToastType.error,
                  description: state.violationsMessage!,
                );
                _cubit.clearMessage();
              }
            },
            builder: (context, state) {
              if (state.campusAreasStatus == CampusAreasStatus.loading ||
                  state.violationsStatus == ViolationsStatus.loading) {
                return const LoadingDialog();
              } else if (state.campusAreasStatus == CampusAreasStatus.error) {
                return Center(
                  child:
                      Text(
                        state.campusAreasMessage ?? AppStrings.errorOccurred,
                      ).tr(),
                );
              } else if (state.violationsStatus == ViolationsStatus.error) {
                return Center(
                  child:
                      Text(
                        state.violationsMessage ?? AppStrings.errorOccurred,
                      ).tr(),
                );
              } else if (state.violationsModel == null ||
                  state.violationsModel!.violationModels.isEmpty) {
                return Center(
                  child:
                      Text(
                        AppStrings.noViolationsFound,
                        style: AppStyles.f20w400,
                      ).tr(),
                );
              } else {
                return SingleChildScrollView(
                  controller: _scrollController,
                  padding: EdgeInsets.symmetric(vertical: 20.h),
                  child: Center(
                    child: Column(
                      children: [
                        _buildDataTable(state),
                        if (state.violationsStatus ==
                            ViolationsStatus.loadingMore)
                          Padding(
                            padding: EdgeInsets.all(12.h),
                            child: const CircularProgressIndicator(),
                          ),
                      ],
                    ),
                  ),
                );
              }
            },
          ),
        ),
      ),
    );
  }

  List<Widget> _buildActions() {
    return [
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
            prefixIcon: const Icon(Icons.search),
            isDense: true,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.r),
              borderSide: BorderSide.none,
            ),
            filled: true,
            fillColor: Theme.of(context).colorScheme.surfaceContainerHigh,
          ),
          onChanged: _onSearchChanged,
        ),
      ),
      10.horizontalSpace,
      _buildViolationTypeDropdown(),
      10.horizontalSpace,
      _buildCampusAreaDropdown(),
      10.horizontalSpace,
      _buildTimeDropdown(),
      10.horizontalSpace,
      _buildStatusDropdown(),
      10.horizontalSpace,
      // Refresh & Restart button
      IconButton(
        icon: Icon(Icons.refresh),
        tooltip: AppStrings.resetAndRefresh,
        style: ButtonStyle(
          backgroundColor: WidgetStatePropertyAll(
            Theme.of(context).colorScheme.primary,
          ),
        ),
        onPressed: () {
          _searchController.clear();
          _cubit.init(context);
        },
      ),
      10.horizontalSpace,
      // Export to excel button
      IconButton(
        icon: Icon(Icons.file_download),
        tooltip: AppStrings.exportToExcel,
        style: ButtonStyle(
          backgroundColor: WidgetStatePropertyAll(
            Theme.of(context).colorScheme.primary,
          ),
        ),
        onPressed: _exportToExcel,
      ),
    ];
  }

  Widget _buildViolationTypeDropdown() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: BlocBuilder<ViolationsCubit, ViolationsState>(
        buildWhen:
            (previous, current) =>
                previous.selectedViolationType != current.selectedViolationType,
        builder: (context, state) {
          return DropdownButton<ViolationTypes?>(
            value: state.selectedViolationType,
            hint: Text(AppStrings.violationType).tr(),
            items: [
              DropdownMenuItem(
                value: null,
                child: Text(AppStrings.allViolationTypes).tr(),
              ),
              ...ViolationTypes.values.map(
                (type) => DropdownMenuItem(
                  value: type,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _buildLeadingListTileIcon(context, asset: type.asset),
                      Text(type.name).tr(),
                    ],
                  ),
                ),
              ),
            ],
            onChanged: (value) {
              _cubit.changeSelectedViolationType(context, type: value);
            },
            dropdownColor: Theme.of(context).colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(12.r),
          );
        },
      ),
    );
  }

  Widget _buildLeadingListTileIcon(
    BuildContext context, {
    required String asset,
  }) {
    return Padding(
      padding: EdgeInsetsDirectional.only(top: 2.5.sp, start: 5.sp, end: 10.sp),
      child: SvgPicture.asset(
        asset,
        width: 20.sp,
        height: 20.sp,
        colorFilter: ColorFilter.mode(
          Theme.of(context).colorScheme.primary,
          BlendMode.srcIn,
        ),
      ),
    );
  }

  Widget _buildCampusAreaDropdown() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: BlocBuilder<ViolationsCubit, ViolationsState>(
        buildWhen:
            (previous, current) =>
                previous.campusAreas != current.campusAreas ||
                previous.selectedCampusArea != current.selectedCampusArea,
        builder: (context, state) {
          return DropdownButton<CampusAreaModel?>(
            value: state.selectedCampusArea,
            hint: Text(AppStrings.campusAreas).tr(),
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
            onChanged: (value) {
              _cubit.changeSelectedCampusArea(context, campusArea: value);
            },
            dropdownColor: Theme.of(context).colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(12.r),
          );
        },
      ),
    );
  }

  Widget _buildTimeDropdown() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: BlocBuilder<ViolationsCubit, ViolationsState>(
        buildWhen:
            (previous, current) =>
                previous.selectedTime != current.selectedTime,
        builder: (context, state) {
          return DropdownButton<TimeFilterTypes?>(
            value: state.selectedTime,
            hint: Text(AppStrings.time).tr(),
            items: [
              DropdownMenuItem(
                value: null,
                child: Text(AppStrings.anyTime).tr(),
              ),
              ...TimeFilterTypes.values.map(
                (time) =>
                    DropdownMenuItem(value: time, child: Text(time.name).tr()),
              ),
            ],
            onChanged: (value) {
              _cubit.changeSelectedTime(context, time: value);
            },
            dropdownColor: Theme.of(context).colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(12.r),
          );
        },
      ),
    );
  }

  Widget _buildStatusDropdown() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: BlocBuilder<ViolationsCubit, ViolationsState>(
        buildWhen:
            (previous, current) =>
                previous.selectedStatus != current.selectedStatus,
        builder: (context, state) {
          return DropdownButton<String?>(
            value: state.selectedStatus,
            hint: Text(AppStrings.status),
            items: [
              DropdownMenuItem(
                value: null,
                child: Text(AppStrings.allStatus).tr(),
              ),
              ...ViolationStatus.values.map(
                (s) =>
                    DropdownMenuItem(value: s.name, child: Text(s.name.tr())),
              ),
            ],
            onChanged: (value) {
              _cubit.changeSelectedStatus(context, status: value);
            },
            dropdownColor: Theme.of(context).colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(12.r),
          );
        },
      ),
    );
  }

  Widget _buildDataTable(ViolationsState state) {
    return DataTable(
      headingTextStyle: AppStyles.f14w600,
      columns: [
        DataColumn(label: Text(AppStrings.type).tr()),
        DataColumn(label: Text(AppStrings.priority).tr()),
        DataColumn(label: Text(AppStrings.status).tr()),
        DataColumn(label: Text(AppStrings.createdAt).tr()),
        DataColumn(label: Text(AppStrings.campusArea).tr()),
        DataColumn(label: Text(AppStrings.actions).tr()),
      ],
      rows:
          state.violationsModel!.violationModels.map((violation) {
            final type =
                ViolationTypes.values
                    .firstWhere((v) => v.id == violation.violationTypeId)
                    .name;
            final priority =
                ViolationTypes.values
                    .firstWhere((v) => v.id == violation.violationTypeId)
                    .priority
                    .name;
            return DataRow(
              cells: [
                DataCell(
                  Row(
                    spacing: 5.sp,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SvgPicture.asset(
                        ViolationTypes.values
                            .firstWhere(
                              (element) =>
                                  element.id == violation.violationTypeId,
                            )
                            .asset,
                        height: 16.sp,
                        width: 16.sp,
                        colorFilter: ColorFilter.mode(
                          Theme.of(context).colorScheme.primary,
                          BlendMode.srcIn,
                        ),
                      ),
                      Text(type).tr(),
                    ],
                  ),
                ),
                DataCell(Text(priority).tr()),
                DataCell(Text(violation.status).tr()),
                DataCell(Text(formatDateTime(violation.createdAt))),
                DataCell(Text(violation.campusArea.name)),
                DataCell(
                  IconButton(
                    icon: Icon(Icons.visibility),
                    onPressed:
                        () => context.goNamed(
                          AppRoutes.violationDetails,
                          pathParameters: {"violationId": "${violation.id}"},
                        ),
                  ),
                ),
              ],
            );
          }).toList(),
    );
  }

  void _exportToExcel() {
    final violations = _cubit.state.violationsModel?.violationModels;
    if (violations == null || violations.isEmpty) {
      AppToast.show(
        context: context,
        type: AppToastType.info,
        description: AppStrings.noDataToExport,
      );
      return;
    }

    final workbook = xlsio.Workbook();
    final sheet = workbook.worksheets[0];
    sheet.name = AppStrings.violations;

    // Headers
    sheet.getRangeByName('A1').setText(AppStrings.id.tr());
    sheet.getRangeByName('B1').setText(AppStrings.type.tr());
    sheet.getRangeByName('C1').setText(AppStrings.priority.tr());
    sheet.getRangeByName('D1').setText(AppStrings.status.tr());
    sheet.getRangeByName('E1').setText(AppStrings.createdAt.tr());
    sheet.getRangeByName('F1').setText(AppStrings.campusArea.tr());
    sheet.getRangeByName('G1').setText(AppStrings.studentsInvolved.tr());
    sheet.getRangeByName('H1').setText(AppStrings.studentsInvolved.tr());
    sheet.getRangeByName('I1').setText(AppStrings.studentsInvolved.tr());

    sheet.getRangeByName('A1:I1').cellStyle.bold = true;

    // Data
    for (var i = 0; i < violations.length; i++) {
      final violation = violations[i];
      final violationType = ViolationTypes.values.firstWhere(
        (v) => v.id == violation.violationTypeId,
        orElse: () => ViolationTypes.other,
      );
      sheet.getRangeByIndex(i + 2, 1).setNumber(violation.id.toDouble());
      sheet.getRangeByIndex(i + 2, 2).setText(violationType.name.tr());
      sheet.getRangeByIndex(i + 2, 3).setText(violationType.priority.name.tr());
      sheet.getRangeByIndex(i + 2, 4).setText(violation.status.tr());
      sheet
          .getRangeByIndex(i + 2, 5)
          .setText(formatDateTime(violation.createdAt));
      sheet.getRangeByIndex(i + 2, 6).setText(violation.campusArea.name);
      sheet
          .getRangeByIndex(i + 2, 7)
          .setText(violation.studentsInfo.toString());
      sheet
          .getRangeByIndex(i + 2, 8)
          .setText(violation.studentsInfo.toString());
      sheet.hyperlinks.add(
          sheet.getRangeByIndex(i + 2, 9),
          xlsio.HyperlinkType.url,
          "${_getCurrentOrigin()}/#/${AppRoutes.violationDetails}/${violation.id}",
        )
        ..textToDisplay = AppStrings.view
        ..screenTip = AppStrings.visitTheDashboard;
    }

    sheet.getRangeByName('A1:I${violations.length + 1}').autoFitColumns();

    // Save and download for web
    final bytes = workbook.saveAsStream();
    final buffer = Uint8List.fromList(bytes).buffer.toJS;
    workbook.dispose();
    final blob = web.Blob(
      JSArray.withLength(1)..[0] = buffer,
      web.BlobPropertyBag(
        type:
            'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
      ),
    );
    final url = web.URL.createObjectURL(blob);
    web.HTMLAnchorElement()
      ..href = url
      ..setAttribute(
        'download',
        'violations-${formatDateTime(DateTime.now())}.xlsx',
      )
      ..click();
    web.URL.revokeObjectURL(url);
  }

  String _getCurrentOrigin() {
    if (!kIsWeb) {
      throw UnsupportedError('getCurrentOrigin() only works on Flutter Web');
    }
    // returns the full origin e.g. "http://localhost:12345"
    // or "https://your-project.web.app"
    return web.window.location.origin;
  }
}
