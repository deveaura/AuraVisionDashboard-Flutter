import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/theme/app_styles.dart';
import '../../data/models/statistics_model.dart';

class ViolationsPerCampusBarChart extends StatelessWidget {
  final List<ViolationsPerCampus> data;
  final String title;

  const ViolationsPerCampusBarChart({
    super.key,
    required this.data,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    // Precompute labels
    final labels = data.map((e) => e.campusArea.name).toList();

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

    final barGroups =
        data.asMap().entries.map((entry) {
          final index = entry.key;
          final e = entry.value;
          return BarChartGroupData(
            x: index,
            barRods: [
              BarChartRodData(
                toY: e.violationsCount.toDouble(),
                color: Theme.of(
                  context,
                ).colorScheme.tertiary.withValues(alpha: 0.8),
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
        padding: EdgeInsets.all(20.sp),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: AppStyles.f20w700),
            SizedBox(height: 20.h),
            Expanded(
              child: BarChart(
                BarChartData(
                  barGroups: barGroups,
                  titlesData: FlTitlesData(
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 40.w,
                        maxIncluded: false,
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: reservedSize,
                        getTitlesWidget: (value, meta) {
                          final index = value.toInt();
                          if (index >= 0 && index < labels.length) {
                            return Text(
                              labels[index],
                              style: AppStyles.f12w500,
                              textAlign: TextAlign.center,
                            );
                          }
                          return const Text('');
                        },
                      ),
                    ),
                    rightTitles: AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    topTitles: AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  barTouchData: BarTouchData(
                    enabled: true,
                    touchTooltipData: BarTouchTooltipData(
                      tooltipPadding: EdgeInsets.all(8.w),
                      tooltipMargin: 8.h,
                      getTooltipItem: (group, groupIndex, rod, rodIndex) {
                        return BarTooltipItem(
                          '${data[group.x].campusArea.name}\n${rod.toY.toInt()}',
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
