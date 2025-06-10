import 'dart:js_interop';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:syncfusion_flutter_xlsio/xlsio.dart' as xlsio;
import 'package:web/web.dart' as web;

import '../../../../../../core/constants/app_strings.dart';
import '../../../../../../core/theme/app_styles.dart';
import '../../../../../../shared/presentation/widgets/loading_dialog.dart';
import '../../../../core/utilities/globals.dart';
import '../../../users/data/enums/user_role_enum.dart';
import '../../data/models/statistics_model.dart';
import '../cubit/statistics_cubit.dart';
import '../widgets/multi_statistic_card.dart';
import '../widgets/statistic_card.dart';
import '../widgets/users_per_campus_bar_chart.dart';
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
        actions: [
          BlocBuilder<StatisticsCubit, StatisticsState>(
            builder: (context, state) {
              return IconButton(
                icon: const Icon(Icons.file_download),
                style: ButtonStyle(
                  backgroundColor: WidgetStatePropertyAll(
                    Theme.of(context).colorScheme.primary,
                  ),
                ),
                onPressed: () {
                  if (_cubit.state.status == StatisticsStatus.loaded) {
                    _exportToExcel(_cubit.state.statistics!);
                  }
                },
                tooltip: AppStrings.exportToExcel.tr(),
              );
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
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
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
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            SizedBox(
              width: 240.w,
              height: 160.h,
              child: StatisticCard(
                icon: Icons.login,
                title: AppStrings.loggedInUsers.tr(),
                value: stats.loggedInUsersCount.toString(),
              ),
            ),
            SizedBox(
              width: 240.w,
              height: 160.h,
              child: StatisticCard(
                icon: Icons.security,
                title: AppStrings.securityAgents.tr(),
                value:
                    stats.totalEnabledUsersPerRole
                        .firstWhere((e) => e.role == UserRole.security.name)
                        .count
                        .toString(),
              ),
            ),
            SizedBox(
              width: 240.w,
              height: 160.h,
              child: StatisticCard(
                icon: Icons.support_agent,
                title: AppStrings.admins.tr(),
                value:
                    stats.totalEnabledUsersPerRole
                        .firstWhere((e) => e.role == UserRole.admin.name)
                        .count
                        .toString(),
              ),
            ),
          ],
        ),
        20.verticalSpace,
        Expanded(
          child: Row(
            children: [
              Expanded(
                child: Builder(
                  builder: (context) {
                    // Map security agents data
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
                    // Map admins data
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
      ],
    );
  }

  Widget _buildViolationStatistics(StatisticsState state) {
    final stats = state.statistics!.violationStatistics;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            SizedBox(
              width: 220.w,
              height: 160.h,
              child: StatisticCard(
                title: AppStrings.detectedByAI.tr(),
                value: stats.totalByDetectionMethod.detectedByAi.toString(),
                icon: Icons.computer,
              ),
            ),
            SizedBox(
              width: 220.w,
              height: 160.h,
              child: StatisticCard(
                title: AppStrings.detectedBySecurity.tr(),
                value:
                    stats.totalByDetectionMethod.detectedBySecurity.toString(),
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
        Expanded(
          child: Row(
            children: [
              Expanded(
                flex: 2,
                child: ViolationsPerTypeBarChart(
                  data: stats.topViolationTypes,
                  title: AppStrings.violationsPerType.tr(),
                ),
              ),
              20.horizontalSpace,
              Expanded(
                flex: 2,
                child: ViolationsPerCampusBarChart(
                  data: stats.violationsPerCampus,
                  title: AppStrings.violationsPerCampus.tr(),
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
      ],
    );
  }

  void _exportToExcel(StatisticsModel stats) {
    final workbook = xlsio.Workbook();
    final userSheet = workbook.worksheets.addWithName('User Statistics');
    userSheet.getRangeByName('A1:B1').cellStyle.bold = true;
    userSheet.getRangeByName('A1').setText(AppStrings.loggedInUsers.tr());
    userSheet
        .getRangeByName('B1')
        .setNumber(stats.userStatistics.loggedInUsersCount.toDouble());

    int row = 2;
    for (var role in stats.userStatistics.totalEnabledUsersPerRole) {
      userSheet.getRangeByName('A$row').setText(role.role.tr());
      userSheet.getRangeByName('B$row').setNumber(role.count.toDouble());
      row++;
    }

    final violationSheet = workbook.worksheets.addWithName(
      'Violation Statistics',
    );
    violationSheet.getRangeByName('A1:B2').cellStyle.bold = true;
    violationSheet.getRangeByName('A1').setText(AppStrings.detectedByAI.tr());
    violationSheet
        .getRangeByName('B1')
        .setNumber(
          stats.violationStatistics.totalByDetectionMethod.detectedByAi
              .toDouble(),
        );
    violationSheet
        .getRangeByName('A2')
        .setText(AppStrings.detectedBySecurity.tr());
    violationSheet
        .getRangeByName('B2')
        .setNumber(
          stats.violationStatistics.totalByDetectionMethod.detectedBySecurity
              .toDouble(),
        );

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
        'statistics-${formatDateTime(DateTime.now())}.xlsx',
      )
      ..click();
    web.URL.revokeObjectURL(url);
  }
}
