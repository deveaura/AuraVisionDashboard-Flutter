import 'dart:js_interop';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_to_pdf/flutter_to_pdf.dart';
import 'package:go_router/go_router.dart';
import 'package:pdf/widgets.dart' as pdf;
import 'package:web/web.dart' as web;

import '../../../../../../core/constants/app_strings.dart';
import '../../../../../../core/theme/app_styles.dart';
import '../../../../../../shared/presentation/widgets/loading_dialog.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utilities/globals.dart';
import '../../../../shared/presentation/widgets/app_toast.dart';
import '../../../users/data/enums/user_role_enum.dart';
import '../../data/models/statistics_model.dart';
import '../cubit/statistics_cubit.dart';
import '../widgets/multi_statistic_card.dart';
import '../widgets/statistic_card.dart';
import '../widgets/users_per_campus_bar_chart.dart';
import '../widgets/violations_frequency_line_chart.dart';
import '../widgets/violations_per_campus_bar_chart.dart';
import '../widgets/violations_per_type_bar_chart.dart';
import '../widgets/violations_status_pie_chart.dart';

enum StatisticsType { users, violations }

class StatisticsPage extends StatefulWidget {
  const StatisticsPage({super.key});

  @override
  State<StatisticsPage> createState() => _StatisticsPageState();
}

class _StatisticsPageState extends State<StatisticsPage> {
  late final StatisticsCubit _cubit;
  StatisticsType _selectedType = StatisticsType.users;
  final ExportDelegate _exportDelegate = ExportDelegate(
    ttfFonts: {'Cairo': AppTheme.assetPath},
  );

  @override
  void initState() {
    super.initState();
    _cubit = BlocProvider.of<StatisticsCubit>(context);
    _cubit.init(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Padding(
          padding: EdgeInsetsDirectional.only(start: 40.w),
          child: Text(AppStrings.statistics, style: AppStyles.f20w700).tr(),
        ),
        surfaceTintColor: Theme.of(context).colorScheme.surface,
        actions: [
          BlocBuilder<StatisticsCubit, StatisticsState>(
            builder: (context, state) {
              return _buildPdfExportButton(context);
            },
          ),
          20.horizontalSpace,
        ],
      ),
      body: SafeArea(
        child: BlocBuilder<StatisticsCubit, StatisticsState>(
          builder: (context, state) {
            if (state.status == StatisticsStatus.loading) {
              return const Center(child: LoadingDialog());
            } else if (state.status == StatisticsStatus.error) {
              return Center(
                child: Text(
                  state.errorMessage ?? AppStrings.errorOccurred.tr(),
                ),
              );
            }
            return Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: Column(
                children: [
                  _buildSegmentedButton(),
                  20.verticalSpace,
                  Expanded(
                    child:
                        _selectedType == StatisticsType.users
                            ? _buildUserStatistics(
                              state.statistics!.userStatistics,
                            )
                            : _buildViolationStatistics(state),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  IconButton _buildPdfExportButton(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.file_download),
      style: ButtonStyle(
        backgroundColor: WidgetStatePropertyAll(
          Theme.of(context).colorScheme.primary,
        ),
      ),
      onPressed: () async {
        if (_cubit.state.status == StatisticsStatus.loaded) {
          LoadingDialog.show(context);
          await _exportToPdf(_cubit.state.statistics!);
          if (context.mounted) context.pop();
        }
      },
      tooltip: AppStrings.exportToExcel.tr(),
    );
  }

  Widget _buildSegmentedButton() {
    return SegmentedButton<StatisticsType>(
      segments: [
        ButtonSegment(
          value: StatisticsType.users,
          label: Text(AppStrings.users).tr(),
          icon: const Icon(Icons.people),
        ),
        ButtonSegment(
          value: StatisticsType.violations,
          label: Text(AppStrings.violations).tr(),
          icon: const Icon(Icons.warning),
        ),
      ],
      selected: {_selectedType},
      onSelectionChanged: (newSelection) {
        setState(() {
          _selectedType = newSelection.first;
        });
      },
      style: SegmentedButton.styleFrom(
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
      ),
    );
  }

  Widget _buildUserStatistics(UserStatisticsModel stats) {
    return ExportFrame(
      exportDelegate: _exportDelegate,
      frameId: "pageOne",
      child: CaptureWrapper(
        key: Key("pageOne"),
        child: Column(
          children: [
            Expanded(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  80.horizontalSpace,
                  Expanded(
                    child: SizedBox(
                      height: 180.h,
                      child: StatisticCard(
                        icon: Icons.login,
                        title: AppStrings.loggedInUsers.tr(),
                        value: stats.loggedInUsersCount.toString(),
                      ),
                    ),
                  ),
                  50.horizontalSpace,
                  Expanded(
                    child: SizedBox(
                      height: 180.h,
                      child: StatisticCard(
                        icon: Icons.security,
                        title: AppStrings.securityAgents.tr(),
                        value:
                            stats.totalEnabledUsersPerRole
                                .firstWhere(
                                  (e) => e.role == UserRole.security.name,
                                )
                                .count
                                .toString(),
                      ),
                    ),
                  ),
                  50.horizontalSpace,
                  Expanded(
                    child: SizedBox(
                      height: 180.h,
                      child: StatisticCard(
                        icon: Icons.support_agent,
                        title: AppStrings.admins.tr(),
                        value:
                            stats.totalEnabledUsersPerRole
                                .firstWhere(
                                  (e) => e.role == UserRole.admin.name,
                                )
                                .count
                                .toString(),
                      ),
                    ),
                  ),
                  80.horizontalSpace,
                ],
              ),
            ),

            Expanded(
              child: Row(
                children: [
                  Expanded(
                    child: Builder(
                      builder: (context) {
                        final securityData =
                            stats.securityAgentsPerCampus
                                .map(
                                  (e) => CampusUserCount(
                                    campusArea: e.campusArea,
                                    count: e.usersCount,
                                  ),
                                )
                                .toList();
                        return UsersPerCampusBarChart(
                          data: securityData,
                          title: AppStrings.securityAgentsPerCampus.tr(),
                        );
                      },
                    ),
                  ),
                  20.horizontalSpace,
                  Expanded(
                    child: Builder(
                      builder: (context) {
                        final adminData =
                            stats.adminsPerCampus
                                .map(
                                  (e) => CampusUserCount(
                                    campusArea: e.campusArea,
                                    count: e.adminsCount,
                                  ),
                                )
                                .toList();
                        return UsersPerCampusBarChart(
                          data: adminData,
                          title: AppStrings.adminsPerCampus.tr(),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
            60.verticalSpace,
          ],
        ),
      ),
    );
  }

  Widget _buildViolationStatistics(StatisticsState state) {
    final stats = state.statistics!.violationStatistics;
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ExportFrame(
            exportDelegate: _exportDelegate,
            frameId: "pageOne",
            child: CaptureWrapper(
              key: Key("pageOne"),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      SizedBox(
                        width: 220.w,
                        height: 160.h,
                        child: StatisticCard(
                          title: AppStrings.detectedByAI.tr(),
                          value:
                              stats.totalByDetectionMethod.detectedByAi
                                  .toString(),
                          icon: Icons.computer,
                        ),
                      ),
                      SizedBox(
                        width: 220.w,
                        height: 160.h,
                        child: StatisticCard(
                          title: AppStrings.detectedBySecurity.tr(),
                          value:
                              stats.totalByDetectionMethod.detectedBySecurity
                                  .toString(),
                          icon: Icons.security,
                        ),
                      ),
                      SizedBox(
                        width: 400.w,
                        height: 140.h,
                        child: MultiStatisticCard(
                          title: AppStrings.violationsByPeriod.tr(),
                          stats: [
                            StatItem(
                              title: AppStrings.today.tr(),
                              value: stats.countsByPeriod.today.toString(),
                            ),
                            StatItem(
                              title: AppStrings.thisWeek.tr(),
                              value: stats.countsByPeriod.week.toString(),
                            ),
                            StatItem(
                              title: AppStrings.thisMonth.tr(),
                              value: stats.countsByPeriod.month.toString(),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  20.verticalSpace,
                  SizedBox(
                    height: 350.h,
                    child: Row(
                      children: [
                        60.horizontalSpace,
                        Expanded(
                          child: TopViolationTypesBarChart(
                            data: stats.topViolationTypes,
                            title: AppStrings.topViolationTypes.tr(),
                          ),
                        ),
                        20.horizontalSpace,
                        Expanded(
                          child: ViolationsPerCampusBarChart(
                            data: stats.violationsPerCampus,
                            title: AppStrings.violationsPerCampus.tr(),
                          ),
                        ),
                        60.horizontalSpace,
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          20.verticalSpace,
          ExportFrame(
            exportDelegate: _exportDelegate,
            frameId: "pageTwo",
            child: CaptureWrapper(
              key: Key("pageTwo"),
              child: SizedBox(
                height: 350.h,
                child: Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: ViolationsFrequencyLineChart(
                        data: stats.frequencyPerMonth,
                      ),
                    ),
                    20.horizontalSpace,
                    Expanded(
                      flex: 1,
                      child: ViolationsStatusPieChart(
                        data: stats.violationsStatusPercentage,
                        title: AppStrings.violationsPerStatus.tr(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          30.verticalSpace,
        ],
      ),
    );
  }

  Future<void> _exportToPdf(StatisticsModel stats) async {
    final originalContext = context;
    final exportOptions = ExportOptions(
      pageFormatOptions: PageFormatOptions.custom(
        width: MediaQuery.sizeOf(context).width,
        height: MediaQuery.sizeOf(context).height,
        marginLeft: 50.w,
        marginTop: 20.h,
      ),
    );
    try {
      final doc = pdf.Document();

      final firstPage = await _exportDelegate.exportToPdfPage(
        "pageOne",
        overrideOptions: exportOptions,
      );
      doc.addPage(firstPage);

      if (_selectedType == StatisticsType.violations) {
        final secondPage = await _exportDelegate.exportToPdfPage(
          "pageTwo",
          overrideOptions: exportOptions,
        );
        doc.addPage(secondPage);
      }

      // Save and download PDF file
      final pdfBytes = await doc.save();
      final buffer = Uint8List.fromList(pdfBytes).buffer.toJS;

      final blob = web.Blob(
        JSArray.withLength(1)..[0] = buffer,
        web.BlobPropertyBag(type: 'application/pdf'),
      );

      final url = web.URL.createObjectURL(blob);
      web.HTMLAnchorElement()
        ..href = url
        ..setAttribute(
          'download',
          'statistics_${formatDateTime(DateTime.now())}.pdf',
        )
        ..click();
      web.URL.revokeObjectURL(url);
    } catch (e) {
      if (!originalContext.mounted) return;
      AppToast.show(
        context: originalContext,
        type: AppToastType.error,
        description: AppStrings.failedToExport,
      );
      debugPrint(e.toString());
    }
  }
}
