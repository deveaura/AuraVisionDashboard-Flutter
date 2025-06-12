import 'dart:ui' as ui;
import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theme/app_styles.dart';
import '../../../violations/data/enums/violation_types_enum.dart';
import '../../data/models/statistics_model.dart';

class TopViolationTypesBarChart extends StatelessWidget {
  final List<TopViolationType> data;
  final String title;

  const TopViolationTypesBarChart({
    super.key,
    required this.data,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    // Precompute labels
    final labels =
        data.map((e) {
          return ViolationTypes.values
              .firstWhere((vt) => vt.id == e.violationTypeId)
              .name
              .tr(); // localized
        }).toList();

    // Figure out the max height of rotated labels
    final textStyle = AppStyles.f12w500.copyWith(
      // match whatever we are using in Text()
      fontSize: 12.sp,
    );
    double maxLabelSize = 0;
    for (var label in labels) {
      final tp = TextPainter(
        text: TextSpan(text: label, style: textStyle),
        textDirection: ui.TextDirection.ltr,
      )..layout();
      // when rotated 90°, the text's width becomes its height:
      maxLabelSize = math.max(maxLabelSize, tp.width);
    }
    // Add a bit of padding so it's not flush against the chart:
    final reservedSize = maxLabelSize + 16;

    // Build bar groups as before:
    final barGroups =
        data.asMap().entries.map((entry) {
          final idx = entry.key;
          final e = entry.value;
          return BarChartGroupData(
            x: idx,
            barRods: [
              BarChartRodData(
                toY: e.count.toDouble(),
                color: Theme.of(
                  context,
                ).colorScheme.secondary.withValues(alpha: 0.8),
                width: 20.w,
                borderRadius: BorderRadius.circular(4.r),
              ),
            ],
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
              child: BarChart(
                BarChartData(
                  rotationQuarterTurns: 1,
                  barGroups: barGroups,
                  titlesData: FlTitlesData(
                    rightTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 40.w,
                        maxIncluded: false,
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: reservedSize, // dynamically computed
                        getTitlesWidget: (value, meta) {
                          final i = value.toInt();
                          if (i < 0 || i >= labels.length) {
                            return const SizedBox.shrink();
                          }
                          return SideTitleWidget(
                            meta: meta,
                            angle: 0,
                            child: Text(
                              labels[i],
                              style: textStyle,
                              textAlign: TextAlign.center,
                            ),
                          );
                        },
                      ),
                    ),
                    topTitles: AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                  ),

                  borderData: FlBorderData(show: false),

                  barTouchData: BarTouchData(
                    enabled: true,
                    touchTooltipData: BarTouchTooltipData(
                      tooltipPadding: EdgeInsets.all(8.w),
                      tooltipMargin: 8.h,
                      fitInsideHorizontally: true,
                      fitInsideVertically: true,
                      getTooltipItem: (group, groupIndex, rod, rodIndex) {
                        return BarTooltipItem(
                          '${rod.toY.toInt()}',
                          AppStyles.f14w600.copyWith(color: Colors.white),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
