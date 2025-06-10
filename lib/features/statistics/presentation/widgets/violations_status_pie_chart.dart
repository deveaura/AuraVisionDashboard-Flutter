import 'package:easy_localization/easy_localization.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/theme/app_styles.dart';
import '../../../../shared/presentation/widgets/app_toast.dart';
import '../../data/models/statistics_model.dart';

class ViolationsStatusPieChart extends StatelessWidget {
  final List<ViolationsStatusPercentage> data;
  final String title;

  const ViolationsStatusPieChart({
    super.key,
    required this.data,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    final sections =
        data.map((e) {
          return PieChartSectionData(
            value: e.percentage,
            title: '${e.percentage.toStringAsFixed(1)}%',
            color: _getColorForStatus(e.violationStatus),
            radius: 70.r,
            titleStyle: AppStyles.f14w600.copyWith(color: Colors.white),
          );
        }).toList();

    return Card(
      elevation: 6,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
      child: Padding(
        padding: EdgeInsets.all(20.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: AppStyles.f20w700),
            SizedBox(height: 20.h),
            Expanded(
              child: PieChart(
                PieChartData(
                  sections: sections,
                  centerSpaceRadius: 40.r,
                  sectionsSpace: 2.r,
                  pieTouchData: PieTouchData(
                    touchCallback: (FlTouchEvent event, pieTouchResponse) {
                      if (event is FlTapUpEvent && pieTouchResponse != null) {
                        final section = pieTouchResponse.touchedSection!;
                        final status =
                            data[section.touchedSectionIndex].violationStatus;
                        AppToast.show(
                          context: context,
                          type: AppToastType.success,
                          description:
                              '$status: ${section.touchedSection!.value.toStringAsFixed(1)}%',
                        );
                      }
                    },
                  ),
                ),
              ),
            ),
            SizedBox(height: 10.h),
            Wrap(
              spacing: 10.w,
              children:
                  data
                      .map(
                        (e) => Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 12.w,
                              height: 12.h,
                              color: _getColorForStatus(e.violationStatus),
                            ),
                            SizedBox(width: 6.w),
                            Text(
                              e.violationStatus.tr(),
                              style: AppStyles.f12w500,
                            ),
                          ],
                        ),
                      )
                      .toList(),
            ),
          ],
        ),
      ),
    );
  }

  Color _getColorForStatus(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return Colors.orange;
      case 'confirmed':
        return Colors.green;
      case 'disclaimed':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}
